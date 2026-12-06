import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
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
          final goalPct = (appState.todayMcqCount / appState.dailyMcqGoal)
              .clamp(0.0, 1.0);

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
                                color: AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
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
                  subtitle: const Text('Add a widget on the home screen'),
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
                        itemCount: 14,
                        itemBuilder: (ctx, i) {
                          final active = i >= 14 - appState.streakDays.clamp(1, 7);
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? AppColors.amber.withValues(alpha: 0.2)
                                  : Theme.of(context)
                                      .dividerColor
                                      .withValues(alpha: 0.14),
                            ),
                            child: Center(
                              child: active
                                  ? const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 16,
                                      color: AppColors.amber,
                                    )
                                  : Text(
                                      '${i + 1}',
                                      style: const TextStyle(fontSize: 11),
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
                              label: 'VIDEOS COMPLETED',
                              value: '$completedVideos',
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'QBANK COMPLETED',
                              value: '$attemptedQs of $totalSubjectQs',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'TESTS COMPLETED',
                              value: '${appState.testResults.length}',
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'VIDEO WATCH TIME',
                              value: '${(completedVideos * 0.6).toStringAsFixed(1)} hr',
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
                              label: 'ACCURACY',
                              value: '${accuracy.toStringAsFixed(0)}%',
                              valueColor: AppColors.primary,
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
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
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
