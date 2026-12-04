import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'quiz_session_screen.dart';

class TestsScreen extends StatelessWidget {
  const TestsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final results = appState.testResults;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'FMGE Test Series',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Timed Grand Tests, Subject Assessments, and Previous Year FMGE Recall Tests with review palette.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ...appState.allTests.map((test) {
          final color = switch (test.category) {
            TestCategory.grand => AppColors.primary,
            TestCategory.pyq => AppColors.amber,
            TestCategory.subject => AppColors.emerald,
          };

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            test.category.label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${test.questionIds.length} Qs • ${test.durationMinutes} min',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      test.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(test.subtitle),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () {
                          final qs = test.questionIds
                              .map((id) => appState.allQuestions
                                  .firstWhere((q) => q.id == id))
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
                        },
                        icon: const Icon(Icons.timer_rounded),
                        label: const Text('Start Test'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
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
                    final test = appState.allTests.firstWhere(
                      (t) => t.id == r.testId,
                      orElse: () => appState.allTests.first,
                    );
                    final qs = test.questionIds
                        .map((id) => appState.allQuestions
                            .firstWhere((q) => q.id == id))
                        .toList();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizSessionScreen(
                          appState: appState,
                          title: 'Review: ${r.testTitle}',
                          questions: qs,
                          examMode: false,
                        ),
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
      timeSpentSeconds:
          (widget.test.durationMinutes * 60) - _remainingSeconds,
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

                Color bg = Theme.of(context).colorScheme.surfaceContainerHighest;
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
                          color: isCurr
                              ? AppColors.primary
                              : Colors.transparent,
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
