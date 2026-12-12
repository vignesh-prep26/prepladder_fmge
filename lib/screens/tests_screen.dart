import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import '../widgets/medical_image_viewer.dart';
import '../widgets/prep_ui.dart';
import 'more_features_screen.dart';
import 'quiz_session_screen.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  TestCategory? _selectedCategory = TestCategory.grand;
  bool _pastExamsMode = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final results = appState.testResults;
    final qText = _query.trim().toLowerCase();
    final editionTests = appState.activeEditionTests;

    final visibleTests = editionTests.where((test) {
      if (_pastExamsMode && test.category != TestCategory.pyq) return false;
      if (!_pastExamsMode &&
          _selectedCategory != null &&
          test.category != _selectedCategory) {
        return false;
      }
      if (qText.isNotEmpty) {
        return test.title.toLowerCase().contains(qText) ||
            test.subtitle.toLowerCase().contains(qText);
      }
      return true;
    }).toList();

    const categoryTabs = [
      TestCategory.grand,
      TestCategory.rrr,
      TestCategory.te,
      TestCategory.mini,
      TestCategory.subject,
    ];

    final pyqCount = appState.allQuestions.where((q) => q.isPyq).length;
    final yearMocks = [
      (year: 'Year 2026', count: '$pyqCount PYQs • subject-wise'),
      (year: 'Year 2025', count: '$pyqCount PYQs • subject-wise'),
      (year: 'Year 2024', count: '$pyqCount PYQs • subject-wise'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EditionSelectorBar(appState: appState),
        const SizedBox(height: 12),
        PrepSearchBar(
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 14),
        // Category tabs with underline (PrepLadder style)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categoryTabs.map((cat) {
              final selected = !_pastExamsMode && _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 22),
                child: InkWell(
                  onTap: () => setState(() {
                    _pastExamsMode = false;
                    _selectedCategory = cat;
                  }),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cat.label,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected
                              ? null
                              : Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 2.5,
                        width: 30,
                        decoration: BoxDecoration(
                          color:
                              selected ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _ModePill(
                label: 'Mock Tests',
                selected: !_pastExamsMode,
                showCheck: true,
                onTap: () => setState(() => _pastExamsMode = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ModePill(
                label: 'Past Exams',
                selected: _pastExamsMode,
                icon: Icons.history_edu_rounded,
                onTap: () => setState(() => _pastExamsMode = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          DateFormat('MMMM yyyy').format(DateTime.now()).toUpperCase(),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 10),
        if (visibleTests.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                  'No tests in this category for the selected edition yet.'),
            ),
          ),
        ...visibleTests.map((test) {
          final comingSoon = test.questionIds.isEmpty;

          void startTest() {
            if (comingSoon) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('This test is coming soon.')),
              );
              return;
            }
            final qs = test.questionIds
                .map(
                    (id) => appState.allQuestions.firstWhere((q) => q.id == id))
                .toList();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TestRunnerScreen(
                  appState: appState,
                  test: test,
                  questions: qs,
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: comingSoon ? null : startTest,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F0FB),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(Icons.emoji_events_rounded,
                            color: AppColors.secondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (comingSoon)
                              Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: Theme.of(context).dividerColor),
                                ),
                                child: const Text(
                                  'COMING SOON',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            Text(
                              test.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.lock_outline_rounded,
                                    size: 13,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color),
                                const SizedBox(width: 4),
                                Text(
                                  '${test.questionIds.length} • ${test.durationMinutes} min',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!comingSoon)
                        FilledButton(
                          onPressed: startTest,
                          child: const Text('Start'),
                        )
                      else
                        const Icon(Icons.hourglass_empty_rounded),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        // YEAR WISE MOCK TESTS (#7/#9/#11)
        const SizedBox(height: 12),
        const Text(
          'YEAR WISE MOCK TESTS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: yearMocks.asMap().entries.map((entry) {
              final ym = entry.value;
              return Column(
                children: [
                  if (entry.key > 0) const Divider(height: 1),
                  ListTile(
                    title: Text(
                      ym.year,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(ym.count),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PyqScreen(appState: appState),
                        ),
                      );
                    },
                  ),
                ],
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 20),
        Text(
          'Recent Test Results',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        if (results.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No mock tests attempted yet. Take a test above!'),
            ),
          )
        else
          ...results.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.emerald.withValues(alpha: 0.14),
                    child: Text(
                      '${r.accuracyPercent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                  title: Text(r.testTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    'Score ${r.correctCount}/${r.totalQuestions} • Wrong ${r.wrongCount} • ${DateFormat.yMMMd().format(r.completedAt)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    final answered = r.answers.entries
                        .map((e) => appState.allQuestions
                            .where((q) => q.id == e.key)
                            .firstOrNull)
                        .whereType<McqQuestion>()
                        .toList();
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Review: ${r.testTitle}'),
                        content: SizedBox(
                          width: 480,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    'Score ${r.correctCount}/${r.totalQuestions} • Wrong ${r.wrongCount} • Skipped ${r.skippedCount}'),
                                const SizedBox(height: 12),
                                if (answered.isEmpty)
                                  const Text(
                                      'No saved answers for this attempt.')
                                else
                                  ...answered.map((q) {
                                    final picked = r.answers[q.id];
                                    final correct = picked == q.correctIndex;
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(
                                        correct
                                            ? Icons.check_circle_rounded
                                            : Icons.cancel_rounded,
                                        color: correct
                                            ? AppColors.emerald
                                            : AppColors.coral,
                                      ),
                                      title: Text(q.topic),
                                      subtitle: Text(
                                          'Your answer: ${picked != null && picked < q.options.length ? q.options[picked] : '—'}\nCorrect: ${q.options[q.correctIndex]}'),
                                      onTap: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => QuizSessionScreen(
                                              appState: appState,
                                              title: q.topic,
                                              questions: [q],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          }),
      ],
    );
  }
}

class TestRunnerScreen extends StatefulWidget {
  const TestRunnerScreen({
    super.key,
    required this.appState,
    required this.test,
    required this.questions,
  });

  final AppState appState;
  final MockTest test;
  final List<McqQuestion> questions;

  @override
  State<TestRunnerScreen> createState() => _TestRunnerScreenState();
}

class _TestRunnerScreenState extends State<TestRunnerScreen> {
  int _index = 0;
  late int _remainingSeconds;
  Timer? _timer;
  final Map<String, int> _answers = {};
  final Set<String> _markedForReview = {};
  bool _finished = false;
  TestResult? _result;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.test.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _finished) return;
      if (_remainingSeconds <= 1) {
        t.cancel();
        _submitTest();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _submitTest() async {
    if (_finished) return;
    _timer?.cancel();
    var correct = 0;
    var wrong = 0;
    var skipped = 0;

    for (final q in widget.questions) {
      final ans = _answers[q.id];
      if (ans == null) {
        skipped++;
      } else {
        await widget.appState.recordMcqAttempt(q, ans);
        if (ans == q.correctIndex) {
          correct++;
        } else {
          wrong++;
        }
      }
    }

    final result = TestResult(
      id: 'res_${DateTime.now().microsecondsSinceEpoch}',
      testId: widget.test.id,
      testTitle: widget.test.title,
      correctCount: correct,
      wrongCount: wrong,
      skippedCount: skipped,
      totalQuestions: widget.questions.length,
      timeSpentSeconds: (widget.test.durationMinutes * 60) - _remainingSeconds,
      completedAt: DateTime.now(),
      answers: Map.from(_answers),
    );
    await widget.appState.saveTestResult(result);
    if (!mounted) return;
    setState(() {
      _finished = true;
      _result = result;
    });
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_finished && _result != null) {
      return _buildScorecard(context, _result!);
    }

    final q = widget.questions[_index];
    final subject = FmgeSeedData.subjectById(q.subjectId);
    final selected = _answers[q.id];
    final marked = _markedForReview.contains(q.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.test.title),
        actions: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _formatClock(_remainingSeconds),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _submitTest,
            child: const Text('Submit'),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: widget.questions.length,
              itemBuilder: (ctx, idx) {
                final item = widget.questions[idx];
                final isAns = _answers.containsKey(item.id);
                final isMark = _markedForReview.contains(item.id);
                final isCurr = idx == _index;

                Color bg =
                    Theme.of(context).colorScheme.surfaceContainerHighest;
                if (isMark) {
                  bg = AppColors.amber.withValues(alpha: 0.35);
                } else if (isAns) {
                  bg = AppColors.emerald.withValues(alpha: 0.28);
                }

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _index = idx),
                    child: Container(
                      width: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              isCurr ? AppColors.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '${idx + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Question ${_index + 1} • ${subject.name}',
                  style: TextStyle(
                    color: subject.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  q.stem,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                if (q.imageAssetPath != null) ...[
                  const SizedBox(height: 12),
                  MedicalImageCard(
                    assetPath: q.imageAssetPath!,
                    caption: '${subject.name} • ${q.topic}',
                    height: 190,
                  ),
                ],
                const SizedBox(height: 16),
                ...List.generate(q.options.length, (optIdx) {
                  final isSelected = selected == optIdx;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _answers[q.id] = optIdx),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.14)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Theme.of(context).dividerColor,
                            width: 1.4,
                          ),
                        ),
                        child: Text(
                          '${String.fromCharCode(65 + optIdx)}. ${q.options[optIdx]}',
                          style: const TextStyle(fontSize: 14.5),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      if (marked) {
                        _markedForReview.remove(q.id);
                      } else {
                        _markedForReview.add(q.id);
                      }
                    });
                  },
                  icon: Icon(
                    marked ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                    color: marked ? AppColors.amber : null,
                  ),
                  label: Text(marked ? 'Marked' : 'Review'),
                ),
                const Spacer(),
                if (_index > 0)
                  TextButton(
                    onPressed: () => setState(() => _index--),
                    child: const Text('Prev'),
                  ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: _index < widget.questions.length - 1
                      ? () => setState(() => _index++)
                      : _submitTest,
                  child: Text(
                    _index < widget.questions.length - 1 ? 'Next' : 'Finish',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScorecard(BuildContext context, TestResult result) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Scorecard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    result.testTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${result.correctCount} / ${result.totalQuestions}',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Accuracy: ${result.accuracyPercent.toStringAsFixed(1)}% • No Negative Marking (FMGE Pattern)',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatPill(
                        label: 'Correct',
                        value: '${result.correctCount}',
                        color: AppColors.emerald,
                      ),
                      _StatPill(
                        label: 'Wrong',
                        value: '${result.wrongCount}',
                        color: AppColors.coral,
                      ),
                      _StatPill(
                        label: 'Skipped',
                        value: '${result.skippedCount}',
                        color: AppColors.amber,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...widget.questions.map((q) {
            final chosen = result.answers[q.id];
            final isRight = chosen == q.correctIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            chosen == null
                                ? Icons.remove_circle_outline
                                : (isRight
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded),
                            color: chosen == null
                                ? AppColors.amber
                                : (isRight
                                    ? AppColors.emerald
                                    : AppColors.coral),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              q.topic,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(q.stem),
                      const SizedBox(height: 6),
                      Text(
                        'Answer: ${String.fromCharCode(65 + q.correctIndex)}. ${q.options[q.correctIndex]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(q.explanation, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Mock Tests / Past Exams toggle pill (PrepLadder style): the selected
/// pill gets a soft blue fill; "Mock Tests" also shows a small blue check.
class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheck;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected
              ? AppColors.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          border: Border.all(
            color:
                selected ? AppColors.primary : Theme.of(context).dividerColor,
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showCheck && selected) ...[
              const Icon(Icons.check_rounded,
                  size: 17, color: AppColors.primary),
              const SizedBox(width: 5),
            ] else if (icon != null) ...[
              Icon(icon, size: 17, color: selected ? AppColors.primary : null),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? AppColors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: color,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
