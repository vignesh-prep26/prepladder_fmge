import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import '../widgets/medical_image_viewer.dart';
import '../widgets/prep_ui.dart';
import '../widgets/video_import_dialog.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'more_features_screen.dart';
import 'tests_screen.dart';
import 'profile_hub_screen.dart';
import 'quiz_session_screen.dart';
import 'streaks_stats_screen.dart';
import 'treasures_screen.dart';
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
  int _dailyQuestionIndex = 0;
  int? _dailySelectedOption;
  bool _showDailyExplanation = false;
  int _continueWatchIndex = 0;
  final PageController _continueWatchController =
      PageController(viewportFraction: 0.92);

  @override
  void dispose() {
    _continueWatchController.dispose();
    super.dispose();
  }

  void _openTreasuresPage(BuildContext context, AppState appState) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Treasures • SPARK • Integrated')),
          body: TreasuresScreen(appState: appState),
        ),
      ),
    );
  }

  void _openProfile(BuildContext context, AppState appState) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileHubScreen(appState: appState),
      ),
    );
  }

  Widget _bandIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.16),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
      ),
    );
  }

  /// Dark-blue header band: "FMGE ▾ / Free Plan" + round icon buttons.
  Widget _buildHeaderBand(BuildContext context, AppState appState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B2E59), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlansScreen(appState: appState),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      appState.selectedGoal,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded,
                        color: Colors.white, size: 20),
                  ],
                ),
                const Text(
                  'Free Plan',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const Spacer(),
          _bandIconButton(
            icon: Icons.local_fire_department_rounded,
            color: Colors.amberAccent,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StreaksStatsScreen(appState: appState),
              ),
            ),
          ),
          _bandIconButton(
            icon: Icons.card_giftcard_rounded,
            color: Colors.white,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReferEarnScreen(appState: appState),
              ),
            ),
          ),
          _bandIconButton(
            icon: Icons.support_agent_rounded,
            color: Colors.white,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SupportScreen(appState: appState),
              ),
            ),
          ),
          _bandIconButton(
            icon: Icons.notifications_rounded,
            color: Colors.white,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NotificationsScreen(appState: appState),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _openProfile(context, appState),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Text(
                  'V',
                  style: TextStyle(
                    color: Color(0xFF1D4ED8),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Wide banner card for the next/continue video with an "Enrol now" button.
  Widget _buildEnrolBanner(BuildContext context, AppState appState) {
    final video = appState.continueWatchingLecture;
    if (video == null) return const SizedBox.shrink();
    final subject = FmgeSeedData.subjectById(video.subjectId);

    void openVideo() => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              appState: appState,
              lecture: video,
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F2942),
            subject.color.withValues(alpha: 0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.play_circle_fill_rounded,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      video.faculty,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
              ),
              onPressed: openVideo,
              child: const Text('Watch now'),
            ),
          ),
        ],
      ),
    );
  }

  /// Shortcut tiles row (QBank Tracker, Compete, PYQ's, Bookmarks,
  /// Custom Module, Treasures, SPARK Flashcard).
  Widget _buildShortcutGrid(BuildContext context, AppState appState) {
    final tiles = <Widget>[
      PrepShortcutTile(
        icon: Icons.fact_check_rounded,
        label: 'QBank Tracker',
        color: AppColors.violet,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('QBank Tracker')),
              body: BookmarksAnalyticsScreen(appState: appState),
            ),
          ),
        ),
      ),
      PrepShortcutTile(
        icon: Icons.groups_rounded,
        label: 'Compete',
        color: AppColors.coral,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CompeteScreen(appState: appState),
          ),
        ),
      ),
      PrepShortcutTile(
        icon: Icons.history_edu_rounded,
        label: "PYQ's",
        color: AppColors.secondary,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PyqScreen(appState: appState),
          ),
        ),
      ),
      PrepShortcutTile(
        icon: Icons.bookmark_rounded,
        label: 'Bookmarks',
        color: AppColors.primary,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Bookmarks, Notes & Analytics')),
              body: BookmarksAnalyticsScreen(appState: appState),
            ),
          ),
        ),
      ),
      PrepShortcutTile(
        icon: Icons.dashboard_customize_rounded,
        label: 'Custom Module',
        color: AppColors.emerald,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CustomModuleScreen(appState: appState),
          ),
        ),
      ),
      PrepShortcutTile(
        icon: Icons.diamond_rounded,
        label: 'Treasures',
        color: AppColors.amber,
        onTap: () => _openTreasuresPage(context, appState),
      ),
      PrepShortcutTile(
        icon: Icons.bolt_rounded,
        label: 'SPARK Flashcard',
        color: AppColors.coral,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('SPARK Flashcards')),
              body: TreasuresScreen(appState: appState, initialModeIndex: 1),
            ),
          ),
        ),
      ),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      childAspectRatio: 0.82,
      children: tiles,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width >= 900;
    final inProgressVideos = appState.activePlayableLectures.where((v) {
      return appState.progressSecondsForVideo(v.id) > 0 &&
          !appState.isVideoCompleted(v.id);
    }).toList();
    final editionQs = appState.activeEditionQuestions;
    final dailyPool = (editionQs.isNotEmpty ? editionQs : appState.allQuestions)
        .take(5)
        .toList();
    final safeDailyIdx =
        dailyPool.isEmpty ? 0 : _dailyQuestionIndex % dailyPool.length;
    final dailyQ = dailyPool[safeDailyIdx];
    final dailyGoalProgress = appState.dailyMcqGoal == 0
        ? 0.0
        : (appState.todayMcqCount / appState.dailyMcqGoal).clamp(0.0, 1.0);

    return ListView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      children: [
        _buildHeaderBand(context, appState),
        const SizedBox(height: 14),
        const Text(
          'Hi, Vignesh',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        Text(
          "Let's continue your ${appState.selectedGoal} prep",
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        _buildEnrolBanner(context, appState),
        const SizedBox(height: 14),
        _buildShortcutGrid(context, appState),
        const SizedBox(height: 16),
        EditionSelectorBar(appState: appState),
        const SizedBox(height: 14),
        _buildHeroBanner(context, appState, dailyGoalProgress),
        const SizedBox(height: 16),
        _buildEditionShowcaseCard(context, appState, isWide),
        const SizedBox(height: 18),
        _buildMostWatchedSection(context, appState),
        if (inProgressVideos.isNotEmpty) ...[
          const SizedBox(height: 18),
          _buildContinueWatchingCarousel(context, appState, inProgressVideos),
        ],
        const SizedBox(height: 18),
        _buildDailyQuestionCard(
          context,
          appState,
          dailyQ,
          safeDailyIdx,
          dailyPool.length,
        ),
        const SizedBox(height: 18),
        _buildCuratedAndFocusSection(context, appState),
        const SizedBox(height: 18),
        if (appState.activePlayableLectures.isEmpty) ...[
          _buildImportPromptCard(context, appState),
          const SizedBox(height: 18),
        ],
        _buildQuickActionsCard(context),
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
        const SizedBox(height: 20),
        _buildReferAndWatermarkSection(context, appState),
      ],
    );
  }

  Widget _buildEditionShowcaseCard(
    BuildContext context,
    AppState appState,
    bool isWide,
  ) {
    final edition = appState.selectedEdition;
    final editionLectures = appState.lecturesForEdition(edition);
    final localCount = editionLectures.where((l) => l.hasPlayableSource).length;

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
            tab: 6,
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
            tab: 7,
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
                        onTap: () {
                          if (f.tab == 4) {
                            _openTreasuresPage(context, appState);
                          } else if (f.tab == 5) {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => Scaffold(
                                  appBar: AppBar(
                                      title:
                                          const Text('Weak-Subject Analytics')),
                                  body: BookmarksAnalyticsScreen(
                                      appState: appState),
                                ),
                              ),
                            );
                          } else if (f.tab == 6) {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PyqScreen(appState: appState),
                              ),
                            );
                          } else if (f.tab == 7) {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => Scaffold(
                                  appBar: AppBar(
                                      title: const Text('SPARK Flashcards')),
                                  body: TreasuresScreen(
                                      appState: appState, initialModeIndex: 1),
                                ),
                              ),
                            );
                          } else {
                            widget.onNavigateTab(f.tab);
                          }
                        },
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
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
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
        image: const DecorationImage(
          image: AssetImage('assets/images/app_hero_banner.jpg'),
          fit: BoxFit.cover,
          opacity: 0.25,
        ),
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
            '${edition.tagline} • ${appState.activePlayableLectures.length} ${edition.title} videos ready • ${appState.totalAttemptedMcqs} MCQs solved',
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
    final ed = appState.selectedEdition;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: ed.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.video_call_rounded,
                  color: ed.accentColor, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Your ${ed.title} Lecture Videos',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'This library is dedicated to ${ed.title} (separate from other versions). Pick files or scan a folder to upload ${ed.title} videos.',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => showVideoImportDialog(
                context,
                appState,
                preselectedEdition: ed,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Videos'),
            ),
          ],
        ),
      ),
    );
  }

  /// CONTINUE WATCHING carousel: in-progress videos as dark gradient
  /// cards (subject label, title, faculty) with a thin red progress bar
  /// along the bottom edge showing the real watched fraction, an
  /// outlined "Continue Watching >" button for the active card and
  /// dot indicators (active dot = dark pill).
  Widget _buildContinueWatchingCarousel(
    BuildContext context,
    AppState appState,
    List<VideoLecture> videos,
  ) {
    final safeIdx = _continueWatchIndex % videos.length;
    final active = videos[safeIdx];

    void openVideo(VideoLecture video) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              appState: appState,
              lecture: video,
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTINUE WATCHING',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 148,
          child: PageView.builder(
            controller: _continueWatchController,
            itemCount: videos.length,
            onPageChanged: (i) => setState(() => _continueWatchIndex = i),
            itemBuilder: (ctx, i) {
              final video = videos[i];
              final subject = FmgeSeedData.subjectById(video.subjectId);
              final totalSec = video.durationMinutes * 60;
              final watchedSec = appState.progressSecondsForVideo(video.id);
              final fraction = totalSec <= 0
                  ? 0.0
                  : (watchedSec / totalSec).clamp(0.0, 1.0).toDouble();
              final minutesLeft = video.durationMinutes - (watchedSec ~/ 60);
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => openVideo(video),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF0B2E4F),
                                subject.color.withValues(alpha: 0.85),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject.name.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.only(right: 56),
                                child: Text(
                                  video.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                video.faculty,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                minutesLeft > 0
                                    ? '$minutesLeft min left'
                                    : 'Almost done',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Positioned(
                          right: 16,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.play_arrow_rounded,
                                  color: Colors.white, size: 26),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 4,
                            color: Colors.white24,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: fraction,
                              child: Container(color: AppColors.coral),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => openVideo(active),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Continue Watching'),
                SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(videos.length, (i) {
            final isActive = i == safeIdx;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: isActive ? AppColors.lightText : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    final actions = [
      (
        icon: Icons.play_lesson_rounded,
        label: 'Video Lectures',
        color: AppColors.primary,
        onTap: () => widget.onNavigateTab(1),
      ),
      (
        icon: Icons.quiz_rounded,
        label: 'Custom QBank',
        color: AppColors.violet,
        onTap: () => widget.onNavigateTab(2),
      ),
      (
        icon: Icons.assignment_turned_in_rounded,
        label: 'Grand Tests',
        color: AppColors.emerald,
        onTap: () => widget.onNavigateTab(3),
      ),
      (
        icon: Icons.auto_awesome_rounded,
        label: 'Treasures',
        color: AppColors.amber,
        onTap: () => _openTreasuresPage(context, widget.appState),
      ),
      (
        icon: Icons.photo_library_rounded,
        label: 'Image Bank & LRR',
        color: AppColors.secondary,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ImageBankPrepAiScreen(
                  appState: widget.appState,
                  initialTabIndex: 0,
                ),
              ),
            ),
      ),
      (
        icon: Icons.psychology_rounded,
        label: 'PrepAI Helper',
        color: AppColors.coral,
        onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ImageBankPrepAiScreen(
                  appState: widget.appState,
                  initialTabIndex: 2,
                ),
              ),
            ),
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
              childAspectRatio: 2.35,
              children: actions.map((item) {
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: item.onTap,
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
                            maxLines: 2,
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

  Widget _buildMostWatchedSection(BuildContext context, AppState appState) {
    final featured = appState.activeEditionLectures.take(4).toList();
    if (featured.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MOST WATCHED • ${appState.selectedEdition.title.toUpperCase()}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (ctx, idx) {
              final lec = featured[idx];
              final subject = FmgeSeedData.subjectById(lec.subjectId);
              return SizedBox(
                width: 270,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => VideoPlayerScreen(
                                appState: appState,
                                lecture: lec,
                              ),
                            ),
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF0F2942),
                                  subject.color.withValues(alpha: 0.85),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.coral,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '#${idx + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      subject.name.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lec.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lec.faculty,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      NotesScreen(appState: appState),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.description_outlined,
                                        size: 16, color: AppColors.emerald),
                                    SizedBox(width: 6),
                                    Text('Notes',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 24,
                            child: VerticalDivider(width: 1),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => QuizSessionScreen(
                                    appState: appState,
                                    title: '${subject.shortName} QBank',
                                    questions: appState.allQuestions
                                        .where((q) => q.subjectId == subject.id)
                                        .toList(),
                                  ),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.quiz_outlined,
                                        size: 16, color: AppColors.amber),
                                    SizedBox(width: 6),
                                    Text('Qbank',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCuratedAndFocusSection(
    BuildContext context,
    AppState appState,
  ) {
    final recallPool =
        appState.allQuestions.where((q) => q.isPyq).take(10).toList();
    final editionTests = appState.activeEditionTests;
    final grandTests =
        editionTests.where((t) => t.category == TestCategory.grand).toList();
    final MockTest? focusTest = grandTests.isNotEmpty
        ? grandTests.first
        : (editionTests.isNotEmpty ? editionTests.first : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compete LIVE card (zip1 #1/#2)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.groups_rounded,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Compete',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.coral),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle,
                                    size: 7, color: AppColors.coral),
                                SizedBox(width: 4),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: AppColors.coral,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Timed PYQ challenge — beat your best score',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: recallPool.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CompeteScreen(appState: appState),
                            ),
                          ),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        // CURATED FOR YOU bright banner
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'CURATED FOR YOU',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [Color(0xFF2D81F7), Color(0xFF229CD8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Play-monitor graphic built from Material shapes/icons.
              SizedBox(
                width: 76,
                height: 64,
                child: Stack(
                  children: [
                    Container(
                      width: 62,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 26),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.amber,
                        ),
                        child: const Icon(Icons.question_mark_rounded,
                            color: Colors.white, size: 17),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Free Videos & Qbank',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Watch expert videos & practice with QBank for free',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          onPressed: () => widget.onNavigateTab(1),
                          child: const Text('Free Videos'),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          onPressed: () => widget.onNavigateTab(2),
                          child: const Text('Free QBank'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // TODAY'S FOCUS — next Grand Test from the real tests data.
        // No LIVE pill: the tests data has no live/scheduled flag.
        if (focusTest != null) ...[
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "TODAY'S FOCUS",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                final test = focusTest;
                if (test.questionIds.isEmpty) {
                  widget.onNavigateTab(3);
                  return;
                }
                final qs = test.questionIds
                    .map((id) => appState.allQuestions
                        .where((q) => q.id == id)
                        .firstOrNull)
                    .whereType<McqQuestion>()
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
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.emoji_events_rounded,
                          color: AppColors.emerald),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            focusTest.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.play_circle_outline_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 5),
                              Text(
                                '${focusTest.questionIds.length} Ques • ${focusTest.durationMinutes} Mins',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReferAndWatermarkSection(BuildContext context, AppState appState) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.percent_rounded,
                      color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REFER & EARN',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Unlock milestone rewards.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Share your study streak and invite peers to prepare with you.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReferEarnScreen(appState: appState),
                    ),
                  ),
                  child: const Text('Refer now'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Opacity(
          opacity: 0.30,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                'MAKE IT ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              Icon(Icons.psychology_rounded, size: 24),
              Text(
                ' STICK',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDailyQuestionCard(
    BuildContext context,
    AppState appState,
    McqQuestion q,
    int dailyIdx,
    int totalDaily,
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
                const Expanded(
                  child: Text(
                    'QUESTIONS OF THE DAY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: AppColors.lightMuted,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    subject.phase.label.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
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
            if (q.imageAssetPath != null) ...[
              const SizedBox(height: 10),
              MedicalImageCard(
                assetPath: q.imageAssetPath!,
                caption: q.topic,
                height: 150,
              ),
            ],
            const SizedBox(height: 12),
            ...List.generate(q.options.length, (idx) {
              final isSelected = _dailySelectedOption == idx;
              final isCorrect = idx == q.correctIndex;
              final showCorrect = answered && isCorrect;
              final showWrong = answered && isSelected && !isCorrect;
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
                      color: showCorrect
                          ? AppColors.emerald.withValues(alpha: 0.12)
                          : showWrong
                              ? AppColors.coral.withValues(alpha: 0.12)
                              : null,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: showCorrect
                            ? AppColors.emerald
                            : showWrong
                                ? AppColors.coral
                                : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: showCorrect
                                ? AppColors.emerald
                                : showWrong
                                    ? AppColors.coral
                                    : null,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: showCorrect
                                  ? AppColors.emerald
                                  : showWrong
                                      ? AppColors.coral
                                      : Theme.of(context).dividerColor,
                            ),
                          ),
                          child: Text(
                            String.fromCharCode(65 + idx),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: showCorrect || showWrong
                                  ? Colors.white
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(q.options[idx])),
                      ],
                    ),
                  ),
                ),
              );
            }),
            if (answered)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(
                    () => _showDailyExplanation = !_showDailyExplanation),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showDailyExplanation
                            ? 'HIDE EXPLANATION'
                            : 'VIEW EXPLANATION',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Icon(
                        _showDailyExplanation
                            ? Icons.expand_less_rounded
                            : Icons.chevron_right_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            if (answered && _showDailyExplanation) ...[
              const SizedBox(height: 6),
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
            const Divider(height: 16),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: dailyIdx > 0
                        ? () => setState(() {
                              _dailyQuestionIndex = dailyIdx - 1;
                              _dailySelectedOption = null;
                              _showDailyExplanation = false;
                            })
                        : null,
                    child: const Text('< PREV'),
                  ),
                  Text(
                    'Question ${dailyIdx + 1} of $totalDaily',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  TextButton(
                    onPressed: dailyIdx + 1 < totalDaily
                        ? () => setState(() {
                              _dailyQuestionIndex = dailyIdx + 1;
                              _dailySelectedOption = null;
                              _showDailyExplanation = false;
                            })
                        : null,
                    child: const Text('NEXT >'),
                  ),
                ],
              ),
            ),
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
        final lectures = appState.lecturesForSubject(
          subject.id,
          edition: appState.selectedEdition,
        );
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
                      editionFilter: appState.selectedEdition,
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
