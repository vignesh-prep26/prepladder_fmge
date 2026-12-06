import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'streaks_stats_screen.dart';

/// Matches Screenshot #4 (User menu & quick actions) plus direct access to
/// PrepAI, Streaks & Statistics, Bookmarks/Error File Analytics, and Settings.
class ProfileHubScreen extends StatelessWidget {
  const ProfileHubScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        icon: Icons.military_tech_rounded,
        label: 'Scholarship Test',
        color: AppColors.primary,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StreaksStatsScreen(appState: appState),
          ),
        ),
      ),
      (
        icon: Icons.workspace_premium_rounded,
        label: 'View plans',
        color: AppColors.amber,
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Active Goal: ${appState.selectedGoal} (${appState.selectedEdition.title}) • All offline modules unlocked.',
            ),
          ),
        ),
      ),
      (
        icon: Icons.psychology_rounded,
        label: 'PrepAI',
        color: AppColors.violet,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ImageBankPrepAiScreen(
              appState: appState,
              initialTabIndex: 2,
            ),
          ),
        ),
      ),
      (
        icon: Icons.support_agent_rounded,
        label: 'Contact Us',
        color: AppColors.secondary,
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Support & Study Guidance available 24x7.'),
          ),
        ),
      ),
      (
        icon: Icons.live_tv_rounded,
        label: 'Webinar',
        color: AppColors.emerald,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ImageBankPrepAiScreen(
              appState: appState,
              initialTabIndex: 1,
            ),
          ),
        ),
      ),
      (
        icon: Icons.report_problem_rounded,
        label: 'Report an Issue',
        color: AppColors.coral,
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Diagnostics & feedback logged locally.'),
          ),
        ),
      ),
      (
        icon: Icons.settings_rounded,
        label: 'Settings',
        color: AppColors.lightMuted,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Analytics, Bookmarks & Settings')),
              body: BookmarksAnalyticsScreen(appState: appState),
            ),
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${appState.selectedGoal} • Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                child: const Icon(
                  Icons.person_rounded,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
              title: const Text(
                'Hi, Learner',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${appState.selectedGoal} • ${appState.selectedEdition.title} • ${appState.streakDays}-day streak',
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width >= 720 ? 4 : 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio:
                MediaQuery.of(context).size.width >= 720 ? 1.5 : 0.95,
            children: actions.map((item) {
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item.icon, color: item.color),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.analytics_rounded,
                      color: AppColors.primary),
                  title: const Text(
                    'Statistics, Knowledge Graph & Error File',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${appState.overallAccuracyPercent.toStringAsFixed(0)}% accuracy • ${appState.errorFileQuestions.length} Error File MCQs',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Analytics & Bookmarks')),
                        body: BookmarksAnalyticsScreen(appState: appState),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_fire_department_rounded,
                      color: AppColors.amber),
                  title: const Text(
                    'Streaks Status & Learning Timeline',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${appState.todayMcqCount} / ${appState.dailyMcqGoal} daily MCQs',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StreaksStatsScreen(appState: appState),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Opacity(
              opacity: 0.32,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'MAKE IT ',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Icon(Icons.psychology_rounded, size: 24),
                  Text(
                    ' STICK',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
