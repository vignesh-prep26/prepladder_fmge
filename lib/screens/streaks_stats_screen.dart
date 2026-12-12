import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'bookmarks_analytics_screen.dart';

/// Matches Screenshots #1, #2, #3, #8: Streaks Status, Widget Guide,
/// Streak Tracker calendar grid, and Subject-filterable Overall Statistics.
class StreaksStatsScreen extends StatefulWidget {
  const StreaksStatsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<StreaksStatsScreen> createState() => _StreaksStatsScreenState();
}

class _StreaksStatsScreenState extends State<StreaksStatsScreen> {
  String? _selectedSubjectId; // null = Overall

  void _showAddWidgetGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Never miss your streak'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Tap and hold on a blank space on your Home Screen, or pinch the screen with two fingers, then tap Widgets.',
                style: TextStyle(fontSize: 13),
              ),
              SizedBox(height: 10),
              Text(
                '2. Scroll through the list of apps to find PrepLadder FMGE and view available streak widgets.',
                style: TextStyle(fontSize: 13),
              ),
              SizedBox(height: 10),
              Text(
                '3. Tap and hold your preferred widget, then drag it to your Home Screen.',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Got It'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;

    return Scaffold(
      appBar: AppBar(
        title: const Text('STREAKS STATUS'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('Detailed Analytics')),
                    body: BookmarksAnalyticsScreen(appState: appState),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.analytics_outlined, size: 18),
            label: const Text('Full Analytics'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final isOverall = _selectedSubjectId == null;
          final completedVideos = isOverall
              ? appState.allLectures
                  .where((v) => appState.isVideoCompleted(v.id))
                  .length
              : appState.completedLecturesCountForSubject(_selectedSubjectId!);
          final totalSubjectQs = isOverall
              ? appState.subjects
                  .fold<int>(0, (sum, s) => sum + s.qbankTotalCount)
              : FmgeSeedData.subjectById(_selectedSubjectId!).qbankTotalCount;
          final attemptedQs = isOverall
              ? appState.totalAttemptedMcqs
              : appState.subjectAttemptedCount(_selectedSubjectId!);
          final accuracy = isOverall
              ? appState.overallAccuracyPercent
              : appState.subjectAccuracyPercent(_selectedSubjectId!);
          final correctQs = isOverall
              ? appState.totalCorrectMcqs
              : ((accuracy / 100) * attemptedQs).round();
          final wrongQs = (attemptedQs - correctQs).clamp(0, attemptedQs);
          final goalPct =
              (appState.todayMcqCount / appState.dailyMcqGoal).clamp(0.0, 1.0);

          // Real watch time from saved per-video progress.
          var watchSeconds = 0;
          for (final v in appState.allLectures) {
            watchSeconds += appState.progressSecondsForVideo(v.id);
          }
          final watchLabel = watchSeconds >= 3600
              ? '${(watchSeconds / 3600).toStringAsFixed(1)} hr'
              : '${(watchSeconds / 60).floor()} min';

          // Average time per question from finished tests.
          var testSeconds = 0;
          var testQuestions = 0;
          for (final r in appState.testResults) {
            testSeconds += r.timeSpentSeconds;
            testQuestions += r.totalQuestions;
          }
          final avgTimeLabel = testQuestions == 0
              ? '0 sec'
              : '${(testSeconds / testQuestions).round()} sec';

          TestCategory? categoryOf(String testId) {
            for (final t in appState.allTests) {
              if (t.id == testId) return t.category;
            }
            return null;
          }

          final discussionCount = appState.testResults
              .where((r) => categoryOf(r.testId) == TestCategory.te)
              .length;
          final pastExamCount = appState.testResults
              .where((r) => categoryOf(r.testId) == TestCategory.pyq)
              .length;
          final overallTestPct = appState.testResults.isEmpty
              ? appState.overallAccuracyPercent
              : appState.testResults
                      .map((r) => r.accuracyPercent)
                      .reduce((a, b) => a + b) /
                  appState.testResults.length;

          // Milestones for the streak progress bar.
          const milestones = [3, 7, 14, 30, 60, 100];
          final nextMilestone = milestones.firstWhere(
            (m) => m > appState.streakDays,
            orElse: () => milestones.last,
          );
          final prevMilestone = milestones
              .where((m) => m <= appState.streakDays)
              .fold(0, (a, b) => a > b ? a : b);
          final milestonePct = nextMilestone == prevMilestone
              ? 1.0
              : ((appState.streakDays - prevMilestone) /
                      (nextMilestone - prevMilestone))
                  .clamp(0.0, 1.0);

          // Current-month streak calendar.
          final now = DateTime.now();
          final firstOfMonth = DateTime(now.year, now.month, 1);
          final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
          final leadingBlanks = firstOfMonth.weekday % 7; // Sunday-first
          final monthLabel = DateFormat('MMMM yyyy').format(now);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Today's Goal card (#8)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        "Today's Goal",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: goalPct == 0 ? 0.15 : goalPct,
                                strokeWidth: 8,
                                color: AppColors.amber,
                                backgroundColor:
                                    AppColors.amber.withValues(alpha: 0.18),
                              ),
                            ),
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColors.amber,
                              size: 40,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Chip(
                        label: Text('Scholar'),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${appState.todayMcqCount} / ${appState.dailyMcqGoal} daily MCQs completed. Keep your preparation consistent!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: AppColors.amber,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'CURRENT STREAK',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${appState.streakDays} days',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'LONGEST STREAK',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${appState.streakDays} days',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Milestones progress (flame track toward the next milestone)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Milestones',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Next Milestone: $nextMilestone days',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: milestonePct == 0 ? 0.04 : milestonePct,
                              minHeight: 10,
                              backgroundColor:
                                  AppColors.amber.withValues(alpha: 0.16),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.amber),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.local_fire_department_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${appState.streakDays} of $nextMilestone days toward your next streak medal',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Never miss your streak (#2 / #3)
              Card(
                color: AppColors.amber.withValues(alpha: 0.10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.amber,
                    child: Icon(Icons.bolt_rounded, color: Colors.white),
                  ),
                  title: const Text(
                    'Never miss your streak',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle:
                      const Text('Guide: add a widget on the home screen'),
                  trailing: const Icon(Icons.arrow_forward_rounded),
                  onTap: () => _showAddWidgetGuide(context),
                ),
              ),
              const SizedBox(height: 12),

              // Streak Tracker (#3)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR STREAK TRACKER',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        monthLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('SUN', style: TextStyle(fontSize: 11)),
                          Text('MON', style: TextStyle(fontSize: 11)),
                          Text('TUE', style: TextStyle(fontSize: 11)),
                          Text('WED', style: TextStyle(fontSize: 11)),
                          Text('THU', style: TextStyle(fontSize: 11)),
                          Text('FRI', style: TextStyle(fontSize: 11)),
                          Text('SAT', style: TextStyle(fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemCount: leadingBlanks + daysInMonth,
                        itemBuilder: (ctx, i) {
                          if (i < leadingBlanks) {
                            return const SizedBox.shrink();
                          }
                          final day = i - leadingBlanks + 1;
                          final isToday = day == now.day;
                          final inStreak = day <= now.day &&
                              day > now.day - appState.streakDays;
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isToday
                                  ? AppColors.primary
                                  : inStreak
                                      ? AppColors.amber.withValues(alpha: 0.2)
                                      : Theme.of(context)
                                          .dividerColor
                                          .withValues(alpha: 0.10),
                            ),
                            child: Center(
                              child: inStreak && !isToday
                                  ? const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 16,
                                      color: AppColors.amber,
                                    )
                                  : Text(
                                      '$day',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isToday
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isToday ? Colors.white : null,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // STATISTICS tabs (#1)
              const Text(
                'STATISTICS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Overall'),
                      selected: _selectedSubjectId == null,
                      onSelected: (_) =>
                          setState(() => _selectedSubjectId = null),
                    ),
                    const SizedBox(width: 6),
                    ...appState.subjects.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(s.name),
                          selected: _selectedSubjectId == s.id,
                          onSelected: (_) =>
                              setState(() => _selectedSubjectId = s.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Statistics metrics grid (#1)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'VIDEO COMPLETED',
                              value: '$completedVideos',
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'QBANK COMPLETED',
                              value: '$attemptedQs',
                              sub: 'of $totalSubjectQs',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'VIDEOS WATCH TIME (OVERALL)',
                              value: watchLabel,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'QUESTIONS ATTEMPTED',
                              value: '$attemptedQs',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'CORRECT',
                              value: '$correctQs',
                              valueColor: AppColors.emerald,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'INCORRECT',
                              value: '$wrongQs',
                              valueColor: AppColors.coral,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'AVG. TIME (OVERALL)',
                              value: avgTimeLabel,
                              valueColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'OVERALL TEST PERFORMANCE',
                              value: '${overallTestPct.toStringAsFixed(0)}%',
                              valueColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'MOCK TESTS',
                              value: '${appState.testResults.length}',
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'DISCUSSION',
                              value: '$discussionCount',
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'PAST EXAMS',
                              value: '$pastExamCount',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.sub,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(width: 5),
              Text(
                sub!,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
