import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/video_import_dialog.dart';
import 'video_player_screen.dart';
import 'videos_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
  });

  final AppState appState;
  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _dailySelectedOption;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width >= 900;
    final continueVideo = appState.continueWatchingLecture;
    final dailyQ = appState.allQuestions.first;
    final dailyGoalProgress = appState.dailyMcqGoal == 0
        ? 0.0
        : (appState.todayMcqCount / appState.dailyMcqGoal).clamp(0.0, 1.0);

    return ListView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      children: [
        _buildEditionTabBar(context, appState),
        const SizedBox(height: 14),
        _buildHeroBanner(context, appState, dailyGoalProgress),
        const SizedBox(height: 16),
        _buildEditionShowcaseCard(context, appState, isWide),
        const SizedBox(height: 18),
        if (appState.playableLectures.isEmpty) ...[
          _buildImportPromptCard(context, appState),
          const SizedBox(height: 18),
        ],
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    if (continueVideo != null)
                      _buildContinueWatchingCard(context, appState, continueVideo),
                    const SizedBox(height: 16),
                    _buildQuickActionsCard(context),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 6,
                child: _buildDailyQuestionCard(context, appState, dailyQ),
              ),
            ],
          )
        else ...[
          if (continueVideo != null) ...[
            _buildContinueWatchingCard(context, appState, continueVideo),
            const SizedBox(height: 16),
          ],
          _buildQuickActionsCard(context),
          const SizedBox(height: 16),
          _buildDailyQuestionCard(context, appState, dailyQ),
        ],
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'High-Weightage FMGE Subjects',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => widget.onNavigateTab(1),
              child: const Text('View all 19'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildTopSubjectsStrip(context, appState),
      ],
    );
  }

  Widget _buildEditionTabBar(BuildContext context, AppState appState) {
    final active = appState.selectedEdition;
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: PrepLadderEdition.values.map((edition) {
          final isSelected = edition == active;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => appState.setEdition(edition),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? edition.accentColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          edition.title,
                          maxLines: 1,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: isSelected
                                ? Colors.white
                                : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          edition.badge,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEditionShowcaseCard(
    BuildContext context,
    AppState appState,
    bool isWide,
  ) {
    final edition = appState.selectedEdition;
    final editionLectures = appState.lecturesForEdition(edition);
    final localCount =
        editionLectures.where((l) => l.hasPlayableSource).length;

    final features = switch (edition) {
      PrepLadderEdition.v6 => [
          (
            title: 'Conceptual Videos 6.0',
            subtitle: '19 FMGE Subjects • Classic Faculty Notes',
            icon: Icons.ondemand_video_rounded,
            tab: 1,
          ),
          (
            title: 'QBank 6.0 Modules',
            subtitle: 'Subject & System-Wise MCQs + Pearls',
            icon: Icons.quiz_rounded,
            tab: 2,
          ),
          (
            title: 'Rapid Revision & Treasures',
            subtitle: 'High-Yield Tables, Mnemonics & Triads',
            icon: Icons.auto_awesome_rounded,
            tab: 4,
          ),
          (
            title: 'FMGE Grand Test Series',
            subtitle: 'Timed 19-Subject Mock Assessments',
            icon: Icons.assignment_turned_in_rounded,
            tab: 3,
          ),
        ],
      PrepLadderEdition.vX => [
          (
            title: 'Video Lectures X',
            subtitle: 'Integrated Clinical Case Discussions',
            icon: Icons.play_lesson_rounded,
            tab: 1,
          ),
          (
            title: 'QBank X Active Guidance',
            subtitle: 'Strike-Through Elimination & Peer Stats',
            icon: Icons.psychology_alt_rounded,
            tab: 2,
          ),
          (
            title: 'Clinical Vignette Recall',
            subtitle: 'FMGE PYQ Mega Bank & Explanations',
            icon: Icons.medical_services_rounded,
            tab: 3,
          ),
          (
            title: 'Image & Table Treasures X',
            subtitle: 'Instant Active Recall Revision Cards',
            icon: Icons.table_chart_rounded,
            tab: 4,
          ),
        ],
      PrepLadderEdition.vXI => [
          (
            title: 'Next-Gen FMGE / NExT XI',
            subtitle: 'Latest 2026 Clinical & Recall Videos',
            icon: Icons.rocket_launch_rounded,
            tab: 1,
          ),
          (
            title: 'Adaptive Custom QBank XI',
            subtitle: 'Incorrect-Only & PYQ Targeted Practice',
            icon: Icons.tune_rounded,
            tab: 2,
          ),
          (
            title: 'Smart Flashcard Mode',
            subtitle: 'Flip-Card Rapid Recall + Custom Notes',
            icon: Icons.style_rounded,
            tab: 4,
          ),
          (
            title: 'Weak-Subject Analytics',
            subtitle: 'Accuracy Breakdown Across 19 Subjects',
            icon: Icons.analytics_rounded,
            tab: 5,
          ),
        ],
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: edition.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        edition.title,
                        style: TextStyle(
                          color: edition.accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '$localCount local videos • ${editionLectures.length} topics',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () => showVideoImportDialog(
                    context,
                    appState,
                    preselectedEdition: edition,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('Add to ${edition.shortLabel}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 680 ? 2 : 1;
                final tileWidth = cols == 2
                    ? (constraints.maxWidth - 10) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: features.map((f) {
                    return SizedBox(
                      width: tileWidth,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => widget.onNavigateTab(f.tab),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: edition.accentColor.withValues(alpha: 0.07),
                            border: Border.all(
                              color:
                                  edition.accentColor.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(f.icon, color: edition.accentColor),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      f.subtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    AppState appState,
    double goalProgress,
  ) {
    final edition = appState.selectedEdition;
    final gradientColors = switch (edition) {
      PrepLadderEdition.v6 => const [
          Color(0xFF1E3A8A),
          Color(0xFF2563EB),
          Color(0xFF0EA5E9),
        ],
      PrepLadderEdition.vX => const [
          Color(0xFF4C1D95),
          Color(0xFF7C3AED),
          Color(0xFF6366F1),
        ],
      PrepLadderEdition.vXI => const [
          Color(0xFF064E3B),
          Color(0xFF059669),
          Color(0xFF0D9488),
        ],
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.medical_information_rounded,
                        size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${edition.title.toUpperCase()} • FMGE SUITE',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded,
                        size: 16, color: Colors.amberAccent),
                    const SizedBox(width: 4),
                    Text(
                      '${appState.streakDays}-day streak',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${appState.daysRemainingForExam} Days Left for FMGE',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${edition.tagline} • ${appState.playableLectures.length} local videos ready • ${appState.totalAttemptedMcqs} MCQs solved',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily MCQ Goal: ${appState.todayMcqCount} / ${appState.dailyMcqGoal}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: goalProgress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.amberAccent),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                ),
                onPressed: () => widget.onNavigateTab(2),
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('Solve QBank'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportPromptCard(BuildContext context, AppState appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.video_call_rounded,
                  color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Your FMGE Lecture Videos',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pick video files or scan a folder on Android or Windows to auto-organize lectures across all 19 subjects.',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => showVideoImportDialog(context, appState),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Videos'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueWatchingCard(
    BuildContext context,
    AppState appState,
    VideoLecture lecture,
  ) {
    final subject = FmgeSeedData.subjectById(lecture.subjectId);
    final savedSec = appState.progressSecondsForVideo(lecture.id);
    final completed = appState.isVideoCompleted(lecture.id);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.play_circle_fill_rounded,
                    color: subject.color, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Continue Learning',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(subject.shortName),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              lecture.title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              '${lecture.chapter} • ${lecture.faculty} • ${lecture.durationMinutes} min',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (completed)
                    const Chip(
                      avatar: Icon(Icons.check_circle,
                          size: 16, color: AppColors.emerald),
                      label: Text('Completed'),
                    )
                  else if (savedSec > 0)
                    Chip(
                      label: Text(
                          'Resume at ${(savedSec ~/ 60).toString().padLeft(2, '0')}:${(savedSec % 60).toString().padLeft(2, '0')}'),
                    )
                  else
                    Chip(
                      label: Text(lecture.hasPlayableSource
                          ? 'Local Video Ready'
                          : 'Syllabus Topic'),
                    ),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => VideoPlayerScreen(
                            appState: appState,
                            lecture: lecture,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Open Player'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    final actions = [
      (
        icon: Icons.play_lesson_rounded,
        label: 'Video Lectures',
        color: AppColors.primary,
        tab: 1,
      ),
      (
        icon: Icons.quiz_rounded,
        label: 'Custom QBank',
        color: AppColors.violet,
        tab: 2,
      ),
      (
        icon: Icons.assignment_turned_in_rounded,
        label: 'Grand Tests',
        color: AppColors.emerald,
        tab: 3,
      ),
      (
        icon: Icons.auto_awesome_rounded,
        label: 'Treasures',
        color: AppColors.amber,
        tab: 4,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PrepLadder FMGE Modules',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.5,
              children: actions.map((item) {
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => widget.onNavigateTab(item.tab),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: item.color.withValues(alpha: 0.10),
                      border: Border.all(
                        color: item.color.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(item.icon, color: item.color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyQuestionCard(
    BuildContext context,
    AppState appState,
    McqQuestion q,
  ) {
    final subject = FmgeSeedData.subjectById(q.subjectId);
    final answered = _dailySelectedOption != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'QBank of the Day',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (q.pyqTag != null) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(q.pyqTag!),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${subject.name} • ${q.topic}',
              style: TextStyle(
                color: subject.color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              q.stem,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 12),
            ...List.generate(q.options.length, (idx) {
              final isSelected = _dailySelectedOption == idx;
              final isCorrect = idx == q.correctIndex;
              Color? tileColor;
              if (answered) {
                if (isCorrect) {
                  tileColor = AppColors.emerald.withValues(alpha: 0.15);
                } else if (isSelected) {
                  tileColor = AppColors.coral.withValues(alpha: 0.15);
                }
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: answered
                      ? null
                      : () async {
                          setState(() => _dailySelectedOption = idx);
                          await appState.recordMcqAttempt(q, idx);
                        },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: answered && isCorrect
                            ? AppColors.emerald
                            : answered && isSelected
                                ? AppColors.coral
                                : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Text('${String.fromCharCode(65 + idx)}. ${q.options[idx]}'),
                  ),
                ),
              );
            }),
            if (answered) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explanation & High-Yield Pearl',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(q.explanation, style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(
                      'Pearl: ${q.pearl}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopSubjectsStrip(BuildContext context, AppState appState) {
    final topSubjects = [...appState.subjects]
      ..sort((a, b) => b.weightageMarks.compareTo(a.weightageMarks));
    final featured = topSubjects.take(6).toList();

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: featured.map((subject) {
        final lectures = appState.lecturesForSubject(subject.id);
        final playable = lectures.where((l) => l.hasPlayableSource).length;
        return SizedBox(
          width: 240,
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SubjectLecturesScreen(
                      appState: appState,
                      subject: subject,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: subject.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(subject.icon, color: subject.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '~${subject.weightageMarks} marks • $playable videos',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
