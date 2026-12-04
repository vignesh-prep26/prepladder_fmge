import 'package:flutter/material.dart';

import '../models/fmge_models.dart';
import '../services/app_updater_service.dart';
import '../state/app_state.dart';
import '../widgets/update_dialog.dart';
import '../widgets/video_import_dialog.dart';
import 'bookmarks_analytics_screen.dart';
import 'home_screen.dart';
import 'qbank_screen.dart';
import 'tests_screen.dart';
import 'treasures_screen.dart';
import 'videos_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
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
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz_rounded,
    ),
    (
      label: 'Tests',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment_rounded,
    ),
    (
      label: 'Treasures',
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome_rounded,
    ),
    (
      label: 'Me',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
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
        onNavigateTab: (idx) => setState(() => _tabIndex = idx),
      ),
      VideosScreen(appState: appState),
      QBankScreen(appState: appState),
      TestsScreen(appState: appState),
      TreasuresScreen(appState: appState),
      BookmarksAnalyticsScreen(appState: appState),
    ];

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showEditionPicker(context, appState),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: appState.selectedEdition.accentColor
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.local_hospital_rounded,
                    color: appState.selectedEdition.accentColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text(
                    'PrepLadder FMGE',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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
                const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Import FMGE Videos',
            onPressed: () => showVideoImportDialog(context, appState),
            icon: const Icon(Icons.video_call_rounded),
          ),
          IconButton(
            tooltip: appState.isDarkMode ? 'Light Theme' : 'Dark Theme',
            onPressed: appState.toggleDarkMode,
            icon: Icon(
              appState.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 6),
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
                Expanded(child: pages[_tabIndex]),
              ],
            )
          : pages[_tabIndex],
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

  Future<void> _showEditionPicker(
    BuildContext context,
    AppState appState,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final active = appState.selectedEdition;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switch PrepLadder FMGE Edition',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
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
