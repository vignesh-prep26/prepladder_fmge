import 'package:flutter/material.dart';

import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'quiz_session_screen.dart';

class QBankScreen extends StatefulWidget {
  const QBankScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<QBankScreen> createState() => _QBankScreenState();
}

class _QBankScreenState extends State<QBankScreen> {
  final Set<String> _selectedSubjects = {};
  String _statusFilter = 'all'; // all, unattempted, incorrect, bookmarked
  bool _pyqOnly = false;
  bool _examMode = false;

  List<McqQuestion> _buildFilteredQuestions(AppState appState) {
    return appState.allQuestions.where((q) {
      if (_selectedSubjects.isNotEmpty &&
          !_selectedSubjects.contains(q.subjectId)) {
        return false;
      }
      if (_pyqOnly && !q.isPyq) return false;
      final attempt = appState.attemptForQuestion(q.id);
      if (_statusFilter == 'unattempted' && attempt != null) return false;
      if (_statusFilter == 'incorrect' &&
          (attempt == null || attempt.isCorrect)) {
        return false;
      }
      if (_statusFilter == 'bookmarked' && !appState.isMcqBookmarked(q.id)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _launchQuiz(List<McqQuestion> questions, String title) {
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No MCQs match the selected filters.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizSessionScreen(
          appState: widget.appState,
          title: title,
          questions: questions,
          examMode: _examMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final matching = _buildFilteredQuestions(appState);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune_rounded, color: AppColors.violet),
                    const SizedBox(width: 8),
                    Text(
                      'Custom QBank Module Builder',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const Spacer(),
                    Chip(label: Text('${matching.length} MCQs matched')),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All MCQs'),
                      selected: _statusFilter == 'all',
                      onSelected: (_) => setState(() => _statusFilter = 'all'),
                    ),
                    ChoiceChip(
                      label: const Text('Unattempted'),
                      selected: _statusFilter == 'unattempted',
                      onSelected: (_) =>
                          setState(() => _statusFilter = 'unattempted'),
                    ),
                    ChoiceChip(
                      label: const Text('Incorrect Only'),
                      selected: _statusFilter == 'incorrect',
                      onSelected: (_) =>
                          setState(() => _statusFilter = 'incorrect'),
                    ),
                    ChoiceChip(
                      label: const Text('Bookmarked'),
                      selected: _statusFilter == 'bookmarked',
                      onSelected: (_) =>
                          setState(() => _statusFilter = 'bookmarked'),
                    ),
                    FilterChip(
                      label: const Text('FMGE PYQs Only'),
                      selected: _pyqOnly,
                      onSelected: (v) => setState(() => _pyqOnly = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exam Mode (Hide explanations until submit)'),
                  subtitle: Text(
                    _examMode
                        ? 'Answers revealed at the end of module'
                        : 'Regular Tutor Mode (Instant answer & Pearl)',
                  ),
                  value: _examMode,
                  onChanged: (v) => setState(() => _examMode = v),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      label: Text(_selectedSubjects.isEmpty
                          ? 'All 19 Subjects Selected'
                          : 'Clear Subject Filter (${_selectedSubjects.length})'),
                      onPressed: () =>
                          setState(() => _selectedSubjects.clear()),
                    ),
                    ...appState.subjects.map((s) {
                      final selected = _selectedSubjects.contains(s.id);
                      return FilterChip(
                        label: Text(s.shortName),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedSubjects.add(s.id);
                            } else {
                              _selectedSubjects.remove(s.id);
                            }
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _launchQuiz(
                      matching,
                      _selectedSubjects.length == 1
                          ? '${appState.subjects.firstWhere((s) => s.id == _selectedSubjects.first).name} Module'
                          : 'Custom FMGE Module',
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text('Start Module (${matching.length} Questions)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Subject-Wise QBank',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        ...appState.subjects.map((subject) {
          final qs = appState.allQuestions
              .where((q) => q.subjectId == subject.id)
              .toList();
          final attempted = appState.subjectAttemptedCount(subject.id);
          final acc = appState.subjectAccuracyPercent(subject.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: subject.color.withValues(alpha: 0.14),
                  child: Icon(subject.icon, color: subject.color),
                ),
                title: Text(
                  subject.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${qs.length} high-yield MCQs • $attempted attempted${attempted > 0 ? ' • ${acc.toStringAsFixed(0)}% accuracy' : ''}',
                ),
                trailing: FilledButton.tonal(
                  onPressed: qs.isEmpty
                      ? null
                      : () => _launchQuiz(qs, '${subject.name} QBank'),
                  child: const Text('Practice'),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
