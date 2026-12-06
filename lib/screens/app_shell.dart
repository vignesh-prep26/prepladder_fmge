import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../services/app_updater_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/appearance_preview_panel.dart';
import '../widgets/update_dialog.dart';
import '../widgets/video_import_dialog.dart';
import 'home_screen.dart';
import 'live_classes_screen.dart';
import 'profile_hub_screen.dart';
import 'qbank_screen.dart';
import 'streaks_stats_screen.dart';
import 'tests_screen.dart';
import 'video_player_screen.dart';
import 'videos_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkStartupUpdates();
    });
  }

  Future<void> _checkStartupUpdates() async {
    final url = widget.appState.updateManifestUrl;
    if (url.isEmpty) return;
    try {
      final update = await AppUpdaterService.checkForUpdate(url);
      if (update != null && mounted) {
        await showUpdateAvailableDialog(context, update);
      }
    } catch (_) {
      // Silent startup check; user can inspect errors manually in Settings.
    }
  }

  static const _destinations = [
    (
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    (
      label: 'Videos',
      icon: Icons.play_circle_outline_rounded,
      selectedIcon: Icons.play_circle_fill_rounded,
    ),
    (
      label: 'QBank',
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist_rounded,
    ),
    (
      label: 'Tests',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description_rounded,
    ),
    (
      label: 'Live',
      icon: Icons.videocam_outlined,
      selectedIcon: Icons.videocam_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 840;

    final pages = [
      HomeScreen(
        appState: appState,
        onNavigateTab: (idx) => setState(() => _tabIndex = idx.clamp(0, 4)),
      ),
      VideosScreen(appState: appState),
      QBankScreen(appState: appState),
      TestsScreen(appState: appState),
      LiveClassesScreen(appState: appState),
    ];

    final mainColumn = Column(
      children: [
        Expanded(child: pages[_tabIndex]),
        if (appState.continueWatchingLecture != null)
          _buildMiniPlayerBar(
              context, appState, appState.continueWatchingLecture!),
      ],
    );

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: isDesktop
          ? null
          : Drawer(
              width: 330,
              child: SafeArea(
                child: AppearancePreviewPanel(
                  appState: appState,
                  onClose: () => Navigator.of(context).pop(),
                ),
              ),
            ),
      appBar: AppBar(
        titleSpacing: 12,
        title: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showGoalsAndEditionSheet(context, appState),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Text(
                    'P',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'PrepLadder ${appState.selectedGoal}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: appState.selectedEdition.accentColor
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    appState.selectedEdition.shortLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: appState.selectedEdition.accentColor,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Streaks & Statistics',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StreaksStatsScreen(appState: appState),
              ),
            ),
            icon: const Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.amber,
            ),
          ),
          IconButton(
            tooltip: 'Import FMGE Videos',
            visualDensity: VisualDensity.compact,
            onPressed: () => showVideoImportDialog(context, appState),
            icon: const Icon(Icons.video_call_rounded),
          ),
          IconButton(
            tooltip: 'Toggle Appearance & Preview Panel',
            visualDensity: VisualDensity.compact,
            onPressed: () {
              if (isDesktop) {
                appState.togglePreviewPanel();
              } else {
                _scaffoldKey.currentState?.openEndDrawer();
              }
            },
            icon: Icon(
              appState.showPreviewPanel && isDesktop
                  ? Icons.view_sidebar_rounded
                  : Icons.palette_outlined,
              color: appState.showPreviewPanel && isDesktop
                  ? Color(appState.accentColorValue)
                  : null,
            ),
          ),
          IconButton(
            tooltip: 'Profile & Settings',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileHubScreen(appState: appState),
              ),
            ),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isDesktop
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _tabIndex,
                  extended: width >= 1120,
                  onDestinationSelected: (idx) =>
                      setState(() => _tabIndex = idx),
                  destinations: _destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: mainColumn),
                if (appState.showPreviewPanel) ...[
                  const VerticalDivider(width: 1),
                  SizedBox(
                    width: 340,
                    child: AppearancePreviewPanel(
                      appState: appState,
                      onClose: appState.togglePreviewPanel,
                    ),
                  ),
                ],
              ],
            )
          : mainColumn,
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
              destinations: _destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _buildMiniPlayerBar(
    BuildContext context,
    AppState appState,
    VideoLecture lecture,
  ) {
    final subject = FmgeSeedData.subjectById(lecture.subjectId);
    final watchedMin = (appState.progressSecondsForVideo(lecture.id) / 60).floor();
    final leftMin = (lecture.durationMinutes - watchedMin).clamp(1, lecture.durationMinutes);

    return Material(
      elevation: 4,
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              appState: appState,
              lecture: lecture,
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: subject.color.withValues(alpha: 0.16),
                child: Icon(subject.icon, color: subject.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lecture.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '$leftMin min left • ${subject.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Play Lecture',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoPlayerScreen(
                      appState: appState,
                      lecture: lecture,
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showGoalsAndEditionSheet(
    BuildContext context,
    AppState appState,
  ) async {
    const goals = ['FMGE', 'NEET PG', 'INI-CET'];

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final active = appState.selectedEdition;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Goals',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: goals.map((g) {
                    final selected = appState.selectedGoal == g;
                    return ChoiceChip(
                      label: Text(g),
                      selected: selected,
                      onSelected: (_) async {
                        await appState.setGoal(g);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    );
                  }).toList(),
                ),
                const Divider(height: 24),
                Text(
                  'Switch PrepLadder Edition',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                ...PrepLadderEdition.values.map((edition) {
                  final selected = edition == active;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      color: selected
                          ? edition.accentColor.withValues(alpha: 0.10)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: selected
                              ? edition.accentColor
                              : Theme.of(ctx).dividerColor,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              edition.accentColor.withValues(alpha: 0.16),
                          child: Text(
                            edition.shortLabel,
                            style: TextStyle(
                              color: edition.accentColor,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        title: Text(
                          edition.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(edition.tagline),
                        trailing: selected
                            ? Icon(Icons.check_circle_rounded,
                                color: edition.accentColor)
                            : const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          await appState.setEdition(edition);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
