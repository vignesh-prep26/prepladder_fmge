import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../services/app_updater_service.dart';
import '../services/supabase_sync_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/update_dialog.dart';
import 'quiz_session_screen.dart';
import 'treasures_screen.dart';
import 'video_player_screen.dart';

class BookmarksAnalyticsScreen extends StatelessWidget {
  const BookmarksAnalyticsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final bookmarkedMcqs = appState.allQuestions
        .where((q) => appState.isMcqBookmarked(q.id))
        .toList();
    final bookmarkedTreasures = appState.allTreasures
        .where((t) => appState.isTreasureBookmarked(t.id))
        .toList();
    final videoBookmarks = appState.allVideoBookmarks;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Analytics'),
              Tab(text: 'Bookmarks'),
              Tab(text: 'Settings'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildAnalyticsTab(context),
                _buildBookmarksTab(
                  context,
                  bookmarkedMcqs,
                  bookmarkedTreasures,
                  videoBookmarks,
                ),
                _buildSettingsTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(BuildContext context) {
    final accuracy = appState.overallAccuracyPercent;
    final completedVideos = appState.allLectures
        .where((v) => appState.isVideoCompleted(v.id))
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricCard(
              title: 'Overall MCQ Accuracy',
              value: '${accuracy.toStringAsFixed(1)}%',
              subtitle:
                  '${appState.totalCorrectMcqs} / ${appState.totalAttemptedMcqs} correct',
              color: AppColors.emerald,
              icon: Icons.analytics_rounded,
            ),
            _MetricCard(
              title: 'Lectures Completed',
              value: '$completedVideos',
              subtitle:
                  '${appState.playableLectures.length} local videos added',
              color: AppColors.primary,
              icon: Icons.ondemand_video_rounded,
            ),
            _MetricCard(
              title: 'Mock Tests Done',
              value: '${appState.testResults.length}',
              subtitle: 'Streak: ${appState.streakDays} days',
              color: AppColors.violet,
              icon: Icons.assignment_turned_in_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          color: AppColors.coral.withValues(alpha: 0.07),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Version XI Error File & SPARK',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${appState.errorFileQuestions.length} wrong MCQs in Error File • ${appState.sparkDueCount} SPARK cards due',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: appState.errorFileQuestions.isEmpty
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => QuizSessionScreen(
                                    appState: appState,
                                    title: 'Error File Review',
                                    questions: appState.errorFileQuestions,
                                  ),
                                ),
                              ),
                      icon: const Icon(Icons.bug_report_rounded, size: 18),
                      label: Text(
                        appState.errorFileQuestions.isEmpty
                            ? 'Error File Clean'
                            : 'Review Error File (${appState.errorFileQuestions.length})',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            appBar:
                                AppBar(title: const Text('SPARK Flashcards')),
                            body: TreasuresScreen(
                                appState: appState, initialModeIndex: 1),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.style_rounded, size: 18),
                      label: Text('SPARK (${appState.sparkDueCount} due)'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Knowledge Graph • Phase Mastery',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
                ...SubjectPhase.values.map((phase) {
                  final pCount = appState.phaseAttemptedCount(phase);
                  final pAcc = appState.phaseAccuracyPercent(phase);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(phase.label,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(pCount == 0
                                ? '0 Qs'
                                : '${pAcc.toStringAsFixed(0)}% ($pCount Qs)'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: pCount == 0 ? 0 : pAcc / 100,
                            minHeight: 7,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 16),
                const Text(
                  'Strike Rate & Error Tag Breakdown',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: appState.errorTagCounts.entries.map((entry) {
                    return Chip(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: entry.value > 0
                          ? AppColors.coral.withValues(alpha: 0.12)
                          : null,
                      label: Text('${entry.key.label}: ${entry.value}'),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Subject-Wise QBank Accuracy',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        ...appState.subjects.map((subject) {
          final attempted = appState.subjectAttemptedCount(subject.id);
          final subAcc = appState.subjectAccuracyPercent(subject.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          attempted == 0
                              ? 'Not started'
                              : '${subAcc.toStringAsFixed(0)}% ($attempted Qs)',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: attempted == 0
                                ? null
                                : (subAcc >= 70
                                    ? AppColors.emerald
                                    : AppColors.amber),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: attempted == 0 ? 0 : subAcc / 100,
                        minHeight: 7,
                        color: subject.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBookmarksTab(
    BuildContext context,
    List bookmarkedMcqs,
    List bookmarkedTreasures,
    List videoBookmarks,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bookmarked MCQs (${bookmarkedMcqs.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (bookmarkedMcqs.isNotEmpty)
              FilledButton.tonal(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizSessionScreen(
                        appState: appState,
                        title: 'Bookmarked MCQs',
                        questions: bookmarkedMcqs.cast(),
                      ),
                    ),
                  );
                },
                child: const Text('Practice All'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (bookmarkedMcqs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('No bookmarked MCQs yet.'),
            ),
          )
        else
          ...bookmarkedMcqs.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(q.topic,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    q.stem,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark_remove_rounded),
                    onPressed: () => appState.toggleMcqBookmark(q.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizSessionScreen(
                        appState: appState,
                        title: q.topic,
                        questions: [q],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Text(
          'Video Timestamp Bookmarks (${videoBookmarks.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        if (videoBookmarks.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('No video timestamp bookmarks yet.'),
            ),
          )
        else
          ...videoBookmarks.map((bm) {
            final lecture = appState.allLectures.firstWhere(
              (v) => v.id == bm.videoId,
              orElse: () => appState.allLectures.first,
            );
            final mins = (bm.timestampSeconds ~/ 60).toString().padLeft(2, '0');
            final secs = (bm.timestampSeconds % 60).toString().padLeft(2, '0');
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Chip(label: Text('$mins:$secs')),
                  title: Text(bm.note),
                  subtitle: Text(lecture.title),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VideoPlayerScreen(
                          appState: appState,
                          lecture: lecture,
                          initialPositionSeconds: bm.timestampSeconds,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }),
        const SizedBox(height: 18),
        Text(
          'Saved Treasures (${bookmarkedTreasures.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        if (bookmarkedTreasures.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('No saved Treasures yet.'),
            ),
          )
        else
          ...bookmarkedTreasures.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(t.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(FmgeSeedData.subjectById(t.subjectId).name),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark_remove_rounded),
                    onPressed: () => appState.toggleTreasureBookmark(t.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Treasures')),
                        body: TreasuresScreen(appState: appState),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSettingsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Comfortable late-night study theme'),
                value: appState.isDarkMode,
                onChanged: (_) => appState.toggleDarkMode(),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Target FMGE Exam Date'),
                subtitle: Text(DateFormat.yMMMMd().format(appState.examDate)),
                trailing: const Icon(Icons.calendar_today_rounded),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: appState.examDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (picked != null) {
                    await appState.updateExamSettings(examDate: picked);
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Daily MCQ Goal'),
                subtitle: Text('${appState.dailyMcqGoal} MCQs / day'),
                trailing: DropdownButton<int>(
                  value: appState.dailyMcqGoal,
                  underline: const SizedBox.shrink(),
                  items: const [25, 50, 100, 150]
                      .map((g) => DropdownMenuItem(
                            value: g,
                            child: Text('$g Qs'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      appState.updateExamSettings(dailyGoal: v);
                    }
                  },
                ),
                onTap: () {
                  const goals = [25, 50, 100, 150];
                  final next = goals.firstWhere(
                    (g) => g > appState.dailyMcqGoal,
                    orElse: () => goals.first,
                  );
                  appState.updateExamSettings(dailyGoal: next);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.system_update_rounded,
                    color: AppColors.primary),
                title: const Text('In-App Update Manifest URL'),
                subtitle: Text(
                  appState.updateManifestUrl.isEmpty
                      ? 'Not configured (tap to set version.json URL)'
                      : appState.updateManifestUrl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.edit_rounded),
                onTap: () => _editUpdateUrl(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.refresh_rounded),
                title: const Text('Check for App Updates'),
                subtitle: const Text(
                  'Fetches version.json and installs newer APK on Android',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => _checkForUpdateNow(context),
                  child: const Text('Check'),
                ),
                onTap: () => _checkForUpdateNow(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.cloud_sync_rounded,
                        color: AppColors.emerald),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Supabase Cloud Sync',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${appState.cloudVideoCount} cloud videos'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Project: ${SupabaseSyncService.supabaseUrl}\nSync ID: ${appState.syncProfileId}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (appState.lastSyncStatus != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    appState.lastSyncStatus!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: appState.isSyncing
                          ? null
                          : () async {
                              final msg = await appState.pushToSupabase();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            },
                      icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                      label: const Text('Push Sync'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: appState.isSyncing
                          ? null
                          : () async {
                              final msg = await appState.syncFromSupabase();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            },
                      icon: const Icon(Icons.cloud_download_rounded, size: 18),
                      label: const Text('Pull Cloud'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final health =
                            await SupabaseSyncService().checkHealth();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(health.message)),
                        );
                      },
                      icon:
                          const Icon(Icons.health_and_safety_rounded, size: 18),
                      label: const Text('Test'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Supabase SQL Schema Setup'),
                            content: const SingleChildScrollView(
                              child: SelectableText(
                                SupabaseSyncService.setupSqlHint,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Close'),
                              ),
                              FilledButton(
                                onPressed: () async {
                                  await Clipboard.setData(
                                    const ClipboardData(
                                      text: SupabaseSyncService.setupSqlHint,
                                    ),
                                  );
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                },
                                child: const Text('Copy SQL'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.code_rounded, size: 18),
                      label: const Text('SQL Setup'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading:
                const Icon(Icons.restart_alt_rounded, color: AppColors.coral),
            title: const Text('Reset Study Progress'),
            subtitle: const Text(
              'Clears solved MCQs, test scores, and completed video ticks (keeps imported videos)',
            ),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Progress?'),
                  content: const Text(
                      'This clears MCQ attempts, test results, and lecture completion marks.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await appState.resetStudyProgress();
              }
            },
          ),
        ),
      ],
    );
  }

  Future<void> _editUpdateUrl(BuildContext context) async {
    final controller = TextEditingController(text: appState.updateManifestUrl);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Manifest URL (version.json)'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Raw URL to version.json',
            hintText:
                'https://raw.githubusercontent.com/USER/REPO/main/version.json',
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
      await appState.setUpdateManifestUrl(saved);
    }
  }

  Future<void> _checkForUpdateNow(BuildContext context) async {
    final url = appState.updateManifestUrl;
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Set your version.json URL first above.'),
        ),
      );
      return;
    }
    try {
      final update = await AppUpdaterService.checkForUpdate(url);
      if (!context.mounted) return;
      if (update == null) {
        final current = await AppUpdaterService.currentAppVersion();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'You are on the latest version (v${current.version}, build ${current.buildNumber}).',
            ),
          ),
        );
      } else {
        await showUpdateAvailableDialog(context, update);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update check failed: $e')),
      );
    }
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
