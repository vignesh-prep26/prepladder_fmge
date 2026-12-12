import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../services/video_player_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.appState,
    required this.lecture,
    this.initialPositionSeconds,
  });

  final AppState appState;
  final VideoLecture lecture;
  final int? initialPositionSeconds;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoLecture _currentLecture;
  late LecturePlaybackHandle _handle;
  late TextEditingController _notesController;
  final FocusNode _keyboardFocusNode = FocusNode();

  double _playbackRate = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<bool>? _playSub;
  DateTime _lastSavedProgressAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _currentLecture = widget.lecture;
    _notesController = TextEditingController(
      text: widget.appState.noteForVideo(_currentLecture.id),
    );
    _handle = LecturePlaybackHandle.create();
    _bindPlayerStreams();
    _openCurrentLecture();
  }

  void _bindPlayerStreams() {
    final player = _handle.player;
    if (player == null) return;

    _posSub = player.stream.position.listen((pos) {
      if (!mounted) return;
      setState(() => _position = pos);
      final now = DateTime.now();
      if (now.difference(_lastSavedProgressAt).inSeconds >= 5) {
        _lastSavedProgressAt = now;
        widget.appState.saveVideoProgress(_currentLecture.id, pos.inSeconds);
      }
    });
    _durSub = player.stream.duration.listen((dur) {
      if (!mounted) return;
      setState(() => _duration = dur);
    });
    _playSub = player.stream.playing.listen((playing) {
      if (!mounted) return;
      setState(() => _isPlaying = playing);
    });
  }

  Future<void> _openCurrentLecture() async {
    if (!_currentLecture.hasPlayableSource) {
      if (_isPlaying) await _handle.playOrPause();
      if (mounted) {
        setState(() {
          _position = Duration.zero;
          _duration = Duration.zero;
        });
      }
      return;
    }
    if (_currentLecture.sourceType == VideoSourceType.network &&
        widget.appState.missingKeyFor(_currentLecture)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter your library key in Me > Settings first.'),
        ));
      }
      return;
    }
    await _handle.open(
      widget.appState.playableUrl(_currentLecture),
      isAsset: _currentLecture.sourceType == VideoSourceType.asset,
    );
    final savedSec = widget.initialPositionSeconds ??
        widget.appState.progressSecondsForVideo(_currentLecture.id);
    if (savedSec > 2) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await _handle.seek(Duration(seconds: savedSec));
    }
  }

  @override
  void dispose() {
    widget.appState.saveVideoProgress(_currentLecture.id, _position.inSeconds);
    _posSub?.cancel();
    _durSub?.cancel();
    _playSub?.cancel();
    _handle.dispose();
    _notesController.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Future<void> _linkLocalVideo() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['mp4', 'mkv', 'mov', 'webm', 'avi', 'm4v'],
    );
    final path = picked?.path;
    if (path == null) return;

    await widget.appState.importVideoFiles(
      [path],
      overrideSubjectId: _currentLecture.subjectId,
      chapterName: _currentLecture.chapter,
    );
    final imported = widget.appState
        .lecturesForSubject(_currentLecture.subjectId)
        .firstWhere(
          (v) => v.sourcePath == path,
          orElse: () => _currentLecture,
        );
    setState(() {
      _currentLecture = imported;
      _notesController.text = widget.appState.noteForVideo(_currentLecture.id);
    });
    await _openCurrentLecture();
  }

  Future<void> _addBookmarkAtCurrentTime() async {
    final controller = TextEditingController();
    final sec = _position.inSeconds;
    final label = _formatDuration(_position);

    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bookmark at $label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Bookmark note',
            hintText: 'e.g. Important table / High-yield pearl',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (note != null && note.isNotEmpty) {
      await widget.appState.addVideoBookmark(_currentLecture.id, sec, note);
    }
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final subject = FmgeSeedData.subjectById(_currentLecture.subjectId);
    final isWide = MediaQuery.of(context).size.width >= 960;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final completed = widget.appState.isVideoCompleted(_currentLecture.id);

        return KeyboardListener(
          focusNode: _keyboardFocusNode,
          autofocus: true,
          onKeyEvent: (event) {
            if (event is! KeyDownEvent) return;
            if (event.logicalKey == LogicalKeyboardKey.space) {
              _handle.playOrPause();
            } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              _handle.seek(_position + const Duration(seconds: 10));
            } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              final next = _position - const Duration(seconds: 10);
              _handle.seek(next.isNegative ? Duration.zero : next);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(_currentLecture.title),
              actions: [
                TextButton.icon(
                  onPressed: () =>
                      widget.appState.toggleVideoCompleted(_currentLecture.id),
                  icon: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: completed ? AppColors.emerald : null,
                  ),
                  label: Text(completed ? 'Completed' : 'Mark Done'),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: isWide
                ? Row(
                    children: [
                      Expanded(
                        flex: 7,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: _buildPlayerArea(context, subject),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        flex: 4,
                        child: _buildSideTabs(context),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      // Scrollable so the video + controls never overflow
                      // on narrow windows or phones.
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: _buildPlayerArea(context, subject),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: _buildSideTabs(context),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildPlayerArea(BuildContext context, FmgeSubject subject) {
    final controller = _handle.controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _currentLecture.hasPlayableSource && controller != null
                ? Video(controller: controller)
                : Container(
                    color: const Color(0xFF0F172A),
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _currentLecture.hasPlayableSource
                                ? Icons.play_circle_outline_rounded
                                : Icons.video_file_rounded,
                            color: Colors.white70,
                            size: 52,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _currentLecture.hasPlayableSource
                                ? 'Video ready (${_currentLecture.sourcePath})'
                                : 'No video file linked to this topic yet',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _linkLocalVideo,
                            icon: const Icon(Icons.folder_open_rounded),
                            label: const Text('Select Local Video File'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Rewind 10s',
                      onPressed: !_currentLecture.hasPlayableSource
                          ? null
                          : () {
                              final target =
                                  _position - const Duration(seconds: 10);
                              _handle.seek(
                                  target.isNegative ? Duration.zero : target);
                            },
                      icon: const Icon(Icons.replay_10_rounded),
                    ),
                    IconButton(
                      tooltip: _isPlaying ? 'Pause' : 'Play',
                      onPressed: _currentLecture.hasPlayableSource
                          ? _handle.playOrPause
                          : null,
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        size: 36,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Forward 10s',
                      onPressed: !_currentLecture.hasPlayableSource
                          ? null
                          : () => _handle
                              .seek(_position + const Duration(seconds: 10)),
                      icon: const Icon(Icons.forward_10_rounded),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    DropdownButton<double>(
                      value: _playbackRate,
                      underline: const SizedBox.shrink(),
                      items: const [0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
                          .map(
                            (r) => DropdownMenuItem<double>(
                              value: r,
                              child: Text('${r}x'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setState(() => _playbackRate = val);
                        _handle.setRate(val);
                      },
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Bookmark Timestamp',
                      onPressed: _currentLecture.hasPlayableSource
                          ? _addBookmarkAtCurrentTime
                          : null,
                      icon: const Icon(Icons.bookmark_add_rounded),
                    ),
                  ],
                ),
                if (_duration.inSeconds > 0)
                  Slider(
                    value: _position.inSeconds
                        .clamp(0, _duration.inSeconds)
                        .toDouble(),
                    max: _duration.inSeconds.toDouble(),
                    onChanged: (v) =>
                        _handle.seek(Duration(seconds: v.toInt())),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${subject.name} • ${_currentLecture.chapter}',
          style: TextStyle(
            color: subject.color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Faculty: ${_currentLecture.faculty} (Windows shortcuts: Space = Play/Pause, ←/→ = ±10s)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildSideTabs(BuildContext context) {
    final bookmarks = widget.appState.bookmarksForVideo(_currentLecture.id);
    final subjectLectures =
        widget.appState.lecturesForSubject(_currentLecture.subjectId);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Bookmarks'),
              Tab(text: 'Notes'),
              Tab(text: 'Playlist'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Bookmarks
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    FilledButton.icon(
                      onPressed: _currentLecture.hasPlayableSource
                          ? _addBookmarkAtCurrentTime
                          : null,
                      icon: const Icon(Icons.bookmark_add_rounded),
                      label:
                          Text('Add Bookmark at ${_formatDuration(_position)}'),
                    ),
                    const SizedBox(height: 12),
                    if (bookmarks.isEmpty)
                      const Text(
                        'No timestamp bookmarks yet. Tap "Add Bookmark" while watching to save high-yield moments.',
                      )
                    else
                      ...bookmarks.map(
                        (bm) => Card(
                          child: ListTile(
                            leading: Chip(
                              label: Text(_formatDuration(
                                  Duration(seconds: bm.timestampSeconds))),
                            ),
                            title: Text(bm.note),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () =>
                                  widget.appState.removeVideoBookmark(bm.id),
                            ),
                            onTap: () => _handle
                                .seek(Duration(seconds: bm.timestampSeconds)),
                          ),
                        ),
                      ),
                  ],
                ),
                // Tab 2: Personal Lecture Notes & Custom Transcripts
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _notesController,
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: const InputDecoration(
                            hintText:
                                'Write high-yield notes, custom transcripts ([mm:ss]), or mnemonics...',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              final stamp = '[${_formatDuration(_position)}] ';
                              final prefix = _notesController.text.isEmpty ||
                                      _notesController.text.endsWith('\n')
                                  ? ''
                                  : '\n';
                              _notesController.text =
                                  '${_notesController.text}$prefix$stamp';
                            },
                            icon: const Icon(Icons.schedule_rounded, size: 18),
                            label: const Text('+ Stamp'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () async {
                                await widget.appState.saveVideoNote(
                                  _currentLecture.id,
                                  _notesController.text,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Lecture note & transcript saved.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.save_rounded),
                              label: const Text('Save Notes'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Tab 3: Playlist
                ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: subjectLectures.length,
                  itemBuilder: (ctx, idx) {
                    final item = subjectLectures[idx];
                    final isCurrent = item.id == _currentLecture.id;
                    return Card(
                      color: isCurrent
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : null,
                      child: ListTile(
                        leading: Icon(
                          isCurrent
                              ? Icons.equalizer_rounded
                              : Icons.play_circle_outline_rounded,
                        ),
                        title: Text(item.title),
                        subtitle: Text(item.chapter),
                        onTap: () async {
                          setState(() {
                            _currentLecture = item;
                            _notesController.text =
                                widget.appState.noteForVideo(item.id);
                          });
                          await _openCurrentLecture();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
