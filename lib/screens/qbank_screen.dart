import 'package:flutter/material.dart';

import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'more_features_screen.dart';
import 'quiz_session_screen.dart';
import 'streaks_stats_screen.dart';
import 'treasures_screen.dart';

class QBankScreen extends StatefulWidget {
  const QBankScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<QBankScreen> createState() => _QBankScreenState();
}

class _QBankScreenState extends State<QBankScreen> {
  final Set<String> _selectedSubjects = {};
  final Set<ProfGroup> _expandedGroups = ProfGroup.values.toSet();
  String _searchQuery = '';
  String _statusFilter = 'all'; // all, unattempted, incorrect, bookmarked
  bool _pyqOnly = false;
  bool _ibqOnly = false;
  bool _examMode = false;
  bool _includeAllEditions = false;

  List<McqQuestion> _buildFilteredQuestions(AppState appState) {
    final qText = _searchQuery.trim().toLowerCase();
    final sourcePool = _includeAllEditions
        ? appState.allQuestions
        : appState.activeEditionQuestions;
    return sourcePool.where((q) {
      if (_selectedSubjects.isNotEmpty &&
          !_selectedSubjects.contains(q.subjectId)) {
        return false;
      }
      if (_pyqOnly && !q.isPyq) return false;
      if (_ibqOnly && q.imageAssetPath == null) return false;
      final attempt = appState.attemptForQuestion(q.id);
      if (_statusFilter == 'unattempted' && attempt != null) return false;
      if (_statusFilter == 'incorrect' &&
          (attempt == null || attempt.isCorrect)) {
        return false;
      }
      if (_statusFilter == 'bookmarked' && !appState.isMcqBookmarked(q.id)) {
        return false;
      }
      if (qText.isNotEmpty) {
        final subName = appState.subjects
            .firstWhere((s) => s.id == q.subjectId,
                orElse: () => appState.subjects.first)
            .name
            .toLowerCase();
        return subName.contains(qText) ||
            q.topic.toLowerCase().contains(qText) ||
            q.stem.toLowerCase().contains(qText);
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
    final qText = _searchQuery.trim().toLowerCase();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EditionSelectorBar(appState: appState),
        const SizedBox(height: 12),

        // Search Bar (#10/#12)
        TextField(
          decoration: InputDecoration(
            hintText: 'Search QBank subjects, topics & MCQs',
            prefixIcon: const Icon(Icons.search_rounded),
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
        const SizedBox(height: 12),

        // Row 1 Quick Cards: QBank Tracker | Compete (#12)
        Row(
          children: [
            Expanded(
              child: _QBankToolTile(
                icon: Icons.track_changes_rounded,
                label: 'QBank Tracker',
                color: AppColors.primary,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StreaksStatsScreen(appState: appState),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QBankToolTile(
                icon: Icons.bolt_rounded,
                label: 'Compete',
                color: AppColors.violet,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CompeteScreen(appState: appState),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 2 Mini Cards: PYQ's | Bookmarks | Custom Module (#12)
        Row(
          children: [
            Expanded(
              child: _QBankMiniTile(
                icon: Icons.history_edu_rounded,
                label: "PYQ's",
                color: AppColors.amber,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PyqScreen(appState: appState),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QBankMiniTile(
                icon: Icons.bookmark_rounded,
                label: 'Bookmarks',
                color: AppColors.coral,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar:
                          AppBar(title: const Text('Bookmarks & Error File')),
                      body: BookmarksAnalyticsScreen(appState: appState),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QBankMiniTile(
                icon: Icons.tune_rounded,
                label: 'Custom Module',
                color: AppColors.primary,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CustomModuleScreen(appState: appState),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 3: Treasures | SPARK Flashcard (#12)
        Row(
          children: [
            Expanded(
              child: _QBankToolTile(
                icon: Icons.diamond_rounded,
                label: 'Treasures',
                color: AppColors.secondary,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Treasures')),
                      body: TreasuresScreen(
                        appState: appState,
                        initialModeIndex: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QBankToolTile(
                icon: Icons.style_rounded,
                label: 'SPARK Flashcard',
                color: AppColors.emerald,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('SPARK Flashcards')),
                      body: TreasuresScreen(
                        appState: appState,
                        initialModeIndex: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Custom QBank Module Builder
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
                    Expanded(
                      child: Text(
                        'Custom QBank Module Builder',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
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
                      label: Text(
                          'Error File (${appState.errorFileQuestions.length})'),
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
                    FilterChip(
                      label: const Text('Image-Based (IBQs)'),
                      selected: _ibqOnly,
                      onSelected: (v) => setState(() => _ibqOnly = v),
                    ),
                    FilterChip(
                      label: const Text('Include All Versions'),
                      selected: _includeAllEditions,
                      onSelected: (v) =>
                          setState(() => _includeAllEditions = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title:
                      const Text('Exam Mode (Hide explanations until submit)'),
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
                      onPressed: _selectedSubjects.isEmpty
                          ? null
                          : () => setState(() => _selectedSubjects.clear()),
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

        // Learning Modules grouped by Prof (#10 & #12)
        Text(
          'Learning Modules',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        ...ProfGroup.values.map((group) {
          final groupSubjects = appState.subjects.where((s) {
            if (s.profGroup != group) return false;
            if (qText.isEmpty) return true;
            return s.name.toLowerCase().contains(qText);
          }).toList();
          if (groupSubjects.isEmpty) return const SizedBox.shrink();
          final expanded = _expandedGroups.contains(group) || qText.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() {
                  if (expanded) {
                    _expandedGroups.remove(group);
                  } else {
                    _expandedGroups.add(group);
                  }
                }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        group.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Icon(expanded ? Icons.remove_rounded : Icons.add_rounded,
                          size: 20),
                    ],
                  ),
                ),
              ),
              if (expanded)
                ...groupSubjects.map((subject) {
                  final sourcePool = _includeAllEditions
                      ? appState.allQuestions
                      : appState.activeEditionQuestions;
                  final qs = sourcePool
                      .where((q) => q.subjectId == subject.id)
                      .toList();
                  final attempted = appState.subjectAttemptedCount(subject.id);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              subject.color.withValues(alpha: 0.14),
                          child: Icon(subject.icon, color: subject.color),
                        ),
                        title: Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '$attempted/${subject.qbankTotalCount} completed • ${qs.length} high-yield MCQs',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: qs.isEmpty
                            ? () {
                                setState(() => _includeAllEditions = true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'No MCQs in this edition — showing all versions.'),
                                  ),
                                );
                              }
                            : () => _launchQuiz(qs, '${subject.name} QBank'),
                      ),
                    ),
                  );
                }),
              const Divider(height: 14),
            ],
          );
        }),

        // Revision Resources (#10: Blueprint & Rapid Revision V XI)
        const SizedBox(height: 8),
        Text(
          'Revision Resources',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text('Quick Revision', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
              child: const Icon(Icons.auto_stories_rounded,
                  color: AppColors.primary),
            ),
            title: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Blueprint',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Text(
                    'NEW',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: const Text('2500+ key repeated topics from all modules'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BlueprintScreen(appState: appState),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.amber.withValues(alpha: 0.14),
              child: const Icon(Icons.bolt_rounded, color: AppColors.amber),
            ),
            title: const Text(
              'Rapid Revision V XI',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text('A holistic solution for swift revision'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ImageBankPrepAiScreen(
                  appState: appState,
                  initialTabIndex: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QBankToolTile extends StatelessWidget {
  const _QBankToolTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QBankMiniTile extends StatelessWidget {
  const _QBankMiniTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
