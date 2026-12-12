import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/medical_image_viewer.dart';

class QuizSessionScreen extends StatefulWidget {
  const QuizSessionScreen({
    super.key,
    required this.appState,
    required this.title,
    required this.questions,
    this.examMode = false,
  });

  final AppState appState;
  final String title;
  final List<McqQuestion> questions;
  final bool examMode;

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  int _index = 0;
  final Map<String, int> _answers = {};
  final Map<String, Set<int>> _eliminated = {};
  bool _submittedExam = false;

  McqQuestion get _current => widget.questions[_index];

  bool get _showSolution {
    if (!_answers.containsKey(_current.id)) return false;
    return !widget.examMode || _submittedExam;
  }

  void _selectOption(int optionIdx) async {
    if (widget.examMode && _submittedExam) return;
    if (!widget.examMode && _answers.containsKey(_current.id)) return;

    setState(() => _answers[_current.id] = optionIdx);
    await widget.appState.recordMcqAttempt(_current, optionIdx);
  }

  void _toggleEliminate(int optionIdx) {
    setState(() {
      final set = _eliminated.putIfAbsent(_current.id, () => {});
      if (set.contains(optionIdx)) {
        set.remove(optionIdx);
      } else {
        set.add(optionIdx);
      }
    });
  }

  Future<void> _editNote() async {
    final controller =
        TextEditingController(text: widget.appState.noteForMcq(_current.id));
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Personal Question Note'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Add a quick mnemonic or reason you missed/got this...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null) {
      await widget.appState.saveMcqNote(_current.id, saved);
      if (mounted) setState(() {});
    }
  }

  void _finishModule() {
    if (widget.examMode && !_submittedExam) {
      setState(() => _submittedExam = true);
    }
    var correct = 0;
    for (final q in widget.questions) {
      if (_answers[q.id] == q.correctIndex) correct++;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Module Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Answered: ${_answers.length} / ${widget.questions.length}'),
            Text('Correct: $correct'),
            Text(
              'Accuracy: ${widget.questions.isEmpty ? 0 : ((correct / widget.questions.length) * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Review Questions'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Exit Module'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subject = FmgeSeedData.subjectById(_current.subjectId);
    final selected = _answers[_current.id];
    final eliminatedSet = _eliminated[_current.id] ?? const <int>{};
    final note = widget.appState.noteForMcq(_current.id);

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final bookmarked = widget.appState.isMcqBookmarked(_current.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              IconButton(
                tooltip: 'Add Note',
                onPressed: _editNote,
                icon: Icon(
                  note.isNotEmpty
                      ? Icons.sticky_note_2_rounded
                      : Icons.note_add_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Bookmark Question',
                onPressed: () => widget.appState.toggleMcqBookmark(_current.id),
                icon: Icon(
                  bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: bookmarked ? AppColors.amber : null,
                ),
              ),
              TextButton(
                onPressed: _finishModule,
                child: Text(
                    widget.examMode && !_submittedExam ? 'Submit' : 'Summary'),
              ),
            ],
          ),
          body: Column(
            children: [
              LinearProgressIndicator(
                value: (_index + 1) / widget.questions.length,
                minHeight: 4,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          label: Text(
                              'Q ${_index + 1} of ${widget.questions.length}'),
                        ),
                        Chip(
                          label: Text(subject.name),
                          backgroundColor:
                              subject.color.withValues(alpha: 0.12),
                        ),
                        Chip(label: Text(_current.topic)),
                        if (_current.pyqTag != null)
                          Chip(
                            label: Text(_current.pyqTag!),
                            backgroundColor:
                                AppColors.amber.withValues(alpha: 0.16),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _current.stem,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    if (_current.imageAssetPath != null) ...[
                      const SizedBox(height: 14),
                      MedicalImageCard(
                        assetPath: _current.imageAssetPath!,
                        caption: '${subject.name} • ${_current.topic}',
                        height: 210,
                      ),
                    ],
                    const SizedBox(height: 16),
                    ...List.generate(_current.options.length, (optIdx) {
                      final isSelected = selected == optIdx;
                      final isCorrect = optIdx == _current.correctIndex;
                      final isEliminated = eliminatedSet.contains(optIdx);

                      Color? bg;
                      Color borderColor = Theme.of(context).dividerColor;
                      if (_showSolution) {
                        if (isCorrect) {
                          bg = AppColors.emerald.withValues(alpha: 0.14);
                          borderColor = AppColors.emerald;
                        } else if (isSelected) {
                          bg = AppColors.coral.withValues(alpha: 0.14);
                          borderColor = AppColors.coral;
                        }
                      } else if (isSelected) {
                        bg = AppColors.primary.withValues(alpha: 0.12);
                        borderColor = AppColors.primary;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _showSolution
                              ? null
                              : () => _selectOption(optIdx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: borderColor, width: 1.3),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor:
                                      borderColor.withValues(alpha: 0.18),
                                  child: Text(
                                    String.fromCharCode(65 + optIdx),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _current.options[optIdx],
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      decoration: isEliminated
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: isEliminated
                                          ? Theme.of(context).disabledColor
                                          : null,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Strike out option',
                                  onPressed: () => _toggleEliminate(optIdx),
                                  icon: Icon(
                                    isEliminated
                                        ? Icons.visibility_off_rounded
                                        : Icons.strikethrough_s_rounded,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Card(
                        color: AppColors.amber.withValues(alpha: 0.10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text('My Note: $note'),
                        ),
                      ),
                    ],
                    if (_showSolution) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    selected == _current.correctIndex
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: selected == _current.correctIndex
                                        ? AppColors.emerald
                                        : AppColors.coral,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    selected == _current.correctIndex
                                        ? 'Correct Answer!'
                                        : 'Correct Option: ${String.fromCharCode(65 + _current.correctIndex)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${_current.peerCorrectPercent}% peers got this right',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (_current.learningObjective != null) ...[
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.emerald
                                        .withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Learning Objective: ${_current.learningObjective!}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              Text(
                                _current.explanation,
                                style: const TextStyle(height: 1.45),
                              ),
                              if (selected != null &&
                                  selected != _current.correctIndex) ...[
                                const SizedBox(height: 12),
                                const Text(
                                  'Tag Error Reason (Error File):',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: McqErrorTag.values.map((tag) {
                                    final activeTag = widget.appState
                                            .attemptForQuestion(_current.id)
                                            ?.errorTag ==
                                        tag;
                                    return ChoiceChip(
                                      label: Text(tag.label),
                                      selected: activeTag,
                                      visualDensity: VisualDensity.compact,
                                      onSelected: (_) => widget.appState
                                          .tagMcqError(_current.id, tag),
                                    );
                                  }).toList(),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'PrepLadder High-Yield Pearl',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(_current.pearl),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          _index > 0 ? () => setState(() => _index--) : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: const Text('Previous'),
                    ),
                    const Spacer(),
                    if (_index < widget.questions.length - 1)
                      FilledButton.icon(
                        onPressed: () => setState(() => _index++),
                        icon: const Icon(Icons.chevron_right_rounded),
                        label: const Text('Next'),
                      )
                    else
                      FilledButton.icon(
                        onPressed: _finishModule,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Finish'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
