import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showVideoImportDialog(
  BuildContext context,
  AppState appState, {
  String? preselectedSubjectId,
  PrepLadderEdition? preselectedEdition,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => _VideoImportDialog(
      appState: appState,
      preselectedSubjectId: preselectedSubjectId,
      preselectedEdition: preselectedEdition,
    ),
  );
}

class _VideoImportDialog extends StatefulWidget {
  const _VideoImportDialog({
    required this.appState,
    this.preselectedSubjectId,
    this.preselectedEdition,
  });

  final AppState appState;
  final String? preselectedSubjectId;
  final PrepLadderEdition? preselectedEdition;

  @override
  State<_VideoImportDialog> createState() => _VideoImportDialogState();
}

class _VideoImportDialogState extends State<_VideoImportDialog> {
  String? _selectedSubjectId;
  late PrepLadderEdition _selectedEdition;
  final TextEditingController _chapterController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  bool _busy = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _selectedSubjectId = widget.preselectedSubjectId;
    _selectedEdition =
        widget.preselectedEdition ?? widget.appState.selectedEdition;
  }

  @override
  void dispose() {
    _chapterController.dispose();
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp4', 'mkv', 'mov', 'webm', 'avi', 'm4v'],
      );
      if (files.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final paths = files.map((f) => f.path).whereType<String>().toList();
      final added = await widget.appState.importVideoFiles(
        paths,
        overrideSubjectId: _selectedSubjectId,
        chapterName: _chapterController.text,
        edition: _selectedEdition,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = added > 0
            ? 'Added $added ${_selectedEdition.title} video lecture(s)!'
            : 'No new video files were added (already imported or unsupported).';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = 'Could not pick video files: $e';
      });
    }
  }

  Future<void> _pickFolder() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final folderUri = await FilePicker.pickDirectory(
        dialogTitle: 'Select Folder Containing FMGE Lecture Videos',
      );
      if (folderUri == null) {
        setState(() => _busy = false);
        return;
      }
      final folderPath = folderUri.scheme == 'file'
          ? folderUri.toFilePath()
          : folderUri.toString();
      final added = await widget.appState.scanFolderForVideos(
        folderPath,
        overrideSubjectId: _selectedSubjectId,
        edition: _selectedEdition,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = added > 0
            ? 'Scanned folder and imported $added ${_selectedEdition.title} lecture(s)!'
            : 'No new supported video files (.mp4, .mkv, .mov, .webm, .avi) found.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = 'Could not scan folder: $e';
      });
    }
  }

  Future<void> _addCloudUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(
          () => _statusMessage = 'Paste a video URL or Supabase link first.');
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final subjectId = _selectedSubjectId ?? FmgeSeedData.subjects.first.id;
    final msg = await widget.appState.addCloudVideoUrl(
      subjectId: subjectId,
      edition: _selectedEdition,
      title: _titleController.text.isEmpty
          ? '${FmgeSeedData.subjectById(subjectId).shortName} (${_selectedEdition.shortLabel}) Lecture'
          : _titleController.text,
      chapter: _chapterController.text,
      url: url,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusMessage = msg;
      _urlController.clear();
      _titleController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.video_library_rounded, color: AppColors.primary),
          SizedBox(width: 10),
          Expanded(child: Text('Import FMGE Videos')),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload local videos or link Supabase/stream URLs directly into ${_selectedEdition.title}.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<PrepLadderEdition>(
                initialValue: _selectedEdition,
                decoration: const InputDecoration(
                  labelText: 'PrepLadder Edition',
                ),
                items: PrepLadderEdition.values
                    .map(
                      (ed) => DropdownMenuItem<PrepLadderEdition>(
                        value: ed,
                        child: Text(ed.title),
                      ),
                    )
                    .toList(),
                onChanged: _busy
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() => _selectedEdition = val);
                        }
                      },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _selectedSubjectId,
                decoration: const InputDecoration(
                  labelText: 'Assign to Subject',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Auto-detect from filename / folder'),
                  ),
                  ...FmgeSeedData.subjects.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s.id,
                      child: Text(s.name),
                    ),
                  ),
                ],
                onChanged: _busy
                    ? null
                    : (val) => setState(() => _selectedSubjectId = val),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _chapterController,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Chapter / Unit Name (optional)',
                  hintText: 'e.g. Cardiology, Neuroanatomy, Rapid Revision',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _pickFiles,
                      icon: const Icon(Icons.file_upload_rounded),
                      label: const Text('Pick Video Files'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _pickFolder,
                      icon: const Icon(Icons.folder_open_rounded),
                      label: const Text('Scan Folder'),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                'Add Video Stream / Supabase Storage URL (${_selectedEdition.shortLabel})',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Lecture Title',
                  hintText: 'e.g. 01 Upper Limb Plexus (Prep X)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _urlController,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Video Stream / Supabase URL',
                  hintText:
                      'https://vmmyjyurfjwsrcjaoosx.supabase.co/storage/v1/...',
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _busy ? null : _addCloudUrl,
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: Text('Add Cloud URL to ${_selectedEdition.title}'),
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: 14),
                const LinearProgressIndicator(),
              ],
              if (_statusMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.emerald.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
