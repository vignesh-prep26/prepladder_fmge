import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'live_classes_screen.dart';
import 'more_features_screen.dart';
import 'tests_screen.dart';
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
                builder: (_) => TestsScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.workspace_premium_rounded,
        label: 'View plans',
        color: AppColors.amber,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlansScreen(appState: appState),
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
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SupportScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.live_tv_rounded,
        label: 'Webinar',
        color: AppColors.emerald,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LiveClassesScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.report_problem_rounded,
        label: 'Report an Issue',
        color: AppColors.coral,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SupportScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.settings_rounded,
        label: 'Settings',
        color: AppColors.lightMuted,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.today_rounded,
        label: 'Daily Quiz',
        color: AppColors.primary,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DailyQuizScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.download_for_offline_rounded,
        label: 'Downloads',
        color: AppColors.secondary,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DownloadsScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.edit_note_rounded,
        label: 'My Notes',
        color: AppColors.emerald,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NotesScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.leaderboard_rounded,
        label: 'Leaderboard',
        color: AppColors.amber,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LeaderboardScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.notifications_rounded,
        label: 'Notifications',
        color: AppColors.coral,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NotificationsScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.search_rounded,
        label: 'Search',
        color: AppColors.violet,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GlobalSearchScreen(appState: appState),
              ),
            ),
      ),
      (
        icon: Icons.card_giftcard_rounded,
        label: 'Refer & Earn',
        color: AppColors.primary,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReferEarnScreen(appState: appState),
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
              leading: const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary,
                child: Text(
                  'V',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              title: const Text(
                'Hi, Vignesh',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${appState.selectedGoal} • Free Plan • ${appState.streakDays}-day streak',
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Menu rows (PrepLadder profile style)
          Card(
            child: Column(
              children: actions.asMap().entries.map((entry) {
                final item = entry.value;
                return Column(
                  children: [
                    if (entry.key > 0) const Divider(height: 1),
                    ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(item.icon, color: item.color, size: 21),
                      ),
                      title: Text(
                        item.label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: item.onTap,
                    ),
                  ],
                );
              }).toList(),
            ),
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
                        appBar:
                            AppBar(title: const Text('Analytics & Bookmarks')),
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
