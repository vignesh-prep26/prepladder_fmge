import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import '../widgets/prep_ui.dart';
import '../widgets/video_import_dialog.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'more_features_screen.dart';
import 'treasures_screen.dart';
import 'video_player_screen.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  SubjectPhase? _selectedPhase;
  String _query = '';
  final Set<ProfGroup> _expandedGroups = ProfGroup.values.toSet();

  void _openBookmarksModal(BuildContext context, AppState appState) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Bookmarks, Notes & Analytics')),
          body: BookmarksAnalyticsScreen(appState: appState),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final activeEdition = appState.selectedEdition;
    final q = _query.trim().toLowerCase();
    final filteredSubjects = appState.subjects.where((s) {
      if (_selectedPhase != null && s.phase != _selectedPhase) return false;
      if (q.isNotEmpty) {
        return s.name.toLowerCase().contains(q) ||
            s.faculty.toLowerCase().contains(q) ||
            s.keywords.any((k) => k.contains(q));
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // Version Switcher: Prep 6.0 | Prep X | Prep XI separate libraries
        EditionSelectorBar(appState: appState),
        const SizedBox(height: 12),

        // Search bar (PrepLadder style) + Add Videos button
        Row(
          children: [
            Expanded(
              child: PrepSearchBar(
                onChanged: (v) => setState(() => _query = v),
                onInfoTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GlobalSearchScreen(appState: appState),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: () => showVideoImportDialog(
                context,
                appState,
                preselectedEdition: activeEdition,
              ),
              icon: const Icon(Icons.video_call_rounded),
              label: Text('Add to ${activeEdition.shortLabel}'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (appState.activePlayableLectures.isEmpty) ...[
          Card(
            color: activeEdition.accentColor.withValues(alpha: 0.08),
            child: ListTile(
              leading: Icon(Icons.upload_file_rounded,
                  color: activeEdition.accentColor),
              title: Text(
                '${activeEdition.title} Video Library is ready for uploads',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${activeEdition.title} videos are kept separate from PrepLadder 6.0. Tap here to add ${activeEdition.title} video files or scan a folder.',
              ),
              trailing: FilledButton(
                onPressed: () => showVideoImportDialog(
                  context,
                  appState,
                  preselectedEdition: activeEdition,
                ),
                child: const Text('Upload'),
              ),
              onTap: () => showVideoImportDialog(
                context,
                appState,
                preselectedEdition: activeEdition,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Top 3 Quick Cards (#45: Bookmarks, Notes, PDFs)
        Row(
          children: [
            Expanded(
              child: _TopQuickCard(
                icon: Icons.bookmark_rounded,
                label: 'Bookmarks',
                color: AppColors.primary,
                onTap: () => _openBookmarksModal(context, appState),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TopQuickCard(
                icon: Icons.edit_note_rounded,
                label: 'Notes',
                color: AppColors.emerald,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotesScreen(appState: appState),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TopQuickCard(
                icon: Icons.picture_as_pdf_rounded,
                label: 'PDFs',
                color: AppColors.coral,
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
        ),
        const SizedBox(height: 12),

        // Phase Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All 19 Subjects'),
                selected: _selectedPhase == null,
                onSelected: (_) => setState(() => _selectedPhase = null),
              ),
              const SizedBox(width: 8),
              ...SubjectPhase.values.map(
                (phase) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(phase.label),
                    selected: _selectedPhase == phase,
                    onSelected: (_) => setState(() => _selectedPhase = phase),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Learning Modules grouped by Prof (#42-#46)
        Text(
          'Learning Modules',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),

        ...ProfGroup.values.map((group) {
          final groupSubjects =
              filteredSubjects.where((s) => s.profGroup == group).toList();
          if (groupSubjects.isEmpty) return const SizedBox.shrink();
          final expanded = _expandedGroups.contains(group) || q.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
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
                      Icon(
                        expanded ? Icons.remove_rounded : Icons.add_rounded,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded)
                ...groupSubjects.map((subject) {
                  final lectures = appState.lecturesForSubject(
                    subject.id,
                    edition: activeEdition,
                  );
                  final completed = lectures
                      .where((v) => appState.isVideoCompleted(v.id))
                      .length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        leading: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: subject.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(subject.icon,
                              color: subject.color, size: 24),
                        ),
                        title: Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: lectures.isEmpty
                            ? Text(
                                subject.faculty,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: completed / lectures.length,
                                      minHeight: 4,
                                      backgroundColor: Theme.of(context)
                                          .dividerColor
                                          .withValues(alpha: 0.5),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          subject.color),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$completed/${lectures.length} completed',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SubjectLecturesScreen(
                              appState: appState,
                              subject: subject,
                              editionFilter: activeEdition,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              const Divider(height: 16),
            ],
          );
        }),

        // Revision Resources (#40)
        const SizedBox(height: 8),
        Text(
          'Revision Resources',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Quick Revision',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        _RevisionResourceTile(
          icon: Icons.map_rounded,
          color: AppColors.violet,
          title: 'Blueprint',
          subtitle: '2500+ key repeated topics from all modules',
          isNew: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlueprintScreen(appState: appState),
            ),
          ),
        ),
        _RevisionResourceTile(
          icon: Icons.biotech_rounded,
          color: AppColors.primary,
          title: 'Dissection Videos',
          subtitle: 'A visual learning solution for clearer Anatomy recall',
          isNew: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SubjectLecturesScreen(
                appState: appState,
                subject: FmgeSeedData.subjectById('anatomy'),
                editionFilter: appState.selectedEdition,
              ),
            ),
          ),
        ),
        _RevisionResourceTile(
          icon: Icons.hub_rounded,
          color: AppColors.emerald,
          title: 'Integrated Essentials',
          subtitle:
              'A structured solution for connected clinical understanding',
          isNew: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Treasures & Integrated XI')),
                body: TreasuresScreen(appState: appState, initialModeIndex: 2),
              ),
            ),
          ),
        ),
        _RevisionResourceTile(
          icon: Icons.bolt_rounded,
          color: AppColors.amber,
          title: 'Rapid Revision V XI',
          subtitle: 'A holistic solution for swift revision',
          isNew: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ImageBankPrepAiScreen(
                appState: appState,
                initialTabIndex: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopQuickCard extends StatelessWidget {
  const _TopQuickCard({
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
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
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

class _RevisionResourceTile extends StatelessWidget {
  const _RevisionResourceTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.isNew,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F0FB),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              if (isNew)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316),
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
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}

class SubjectLecturesScreen extends StatefulWidget {
  const SubjectLecturesScreen({
    super.key,
    required this.appState,
    required this.subject,
    this.editionFilter,
  });

  final AppState appState;
  final FmgeSubject subject;
  final PrepLadderEdition? editionFilter;

  @override
  State<SubjectLecturesScreen> createState() => _SubjectLecturesScreenState();
}

class _SubjectLecturesScreenState extends State<SubjectLecturesScreen> {
  String _statusFilter = 'All';
  String _lectureQuery = '';
  bool _showSearch = false;
  String _sortMode = 'order'; // order | title | duration

  static const _filterTabs = [
    'All',
    'Free',
    'Completed',
    'Not Started',
    'Paused',
    'Downloaded',
  ];

  void _showFacultyBioModal(BuildContext context) {
    final s = widget.subject;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FacultyAvatar(faculty: s.faculty, color: s.color, radius: 34),
              const SizedBox(height: 12),
              Text(
                s.faculty,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.facultyBio.isNotEmpty
                    ? s.facultyBio
                    : 'Senior PrepLadder FMGE faculty for ${s.name}.',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final subject = widget.subject;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final activeEdition = appState.selectedEdition;
        final allSubjectLectures = appState.lecturesForSubject(
          subject.id,
          edition: activeEdition,
        );

        final query = _lectureQuery.trim().toLowerCase();
        final filtered = allSubjectLectures.where((lec) {
          final completed = appState.isVideoCompleted(lec.id);
          final sec = appState.progressSecondsForVideo(lec.id);
          final matchesStatus = switch (_statusFilter) {
            'Free' => lec.tags.contains('Free'),
            'Completed' => completed,
            'Not Started' => !completed && sec == 0,
            'Paused' => !completed && sec > 0,
            'Downloaded' => lec.sourceType == VideoSourceType.localFile ||
                lec.sourceType == VideoSourceType.asset,
            _ => true,
          };
          if (!matchesStatus) return false;
          if (query.isNotEmpty && !lec.title.toLowerCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        if (_sortMode == 'title') {
          filtered.sort((a, b) => a.title.compareTo(b.title));
        } else if (_sortMode == 'duration') {
          filtered
              .sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
        }

        // Continuous numbering across all topic sections (PrepLadder style):
        // numbers never restart when a new chapter/section begins.
        final numberOf = <String, int>{
          for (var i = 0; i < filtered.length; i++) filtered[i].id: i + 1,
        };

        // Group lectures by chapter preserving list order.
        final grouped = <String, List<VideoLecture>>{};
        for (final lec in filtered) {
          grouped.putIfAbsent(lec.chapter, () => []).add(lec);
        }

        void openImport() => showVideoImportDialog(
              context,
              appState,
              preselectedSubjectId: subject.id,
              preselectedEdition: activeEdition,
            );

        return Scaffold(
          appBar: AppBar(
            title: Text(subject.name),
            actions: [
              IconButton(
                tooltip: 'Search in ${subject.name}',
                onPressed: () => setState(() => _showSearch = !_showSearch),
                icon: const Icon(Icons.search_rounded),
              ),
              PopupMenuButton<String>(
                tooltip: 'Sort lectures',
                icon: const Icon(Icons.sort_rounded),
                initialValue: _sortMode,
                onSelected: (v) => setState(() => _sortMode = v),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'order',
                    child: Text('Curriculum order'),
                  ),
                  PopupMenuItem(value: 'title', child: Text('Title A–Z')),
                  PopupMenuItem(value: 'duration', child: Text('Duration')),
                ],
              ),
              IconButton(
                tooltip: 'Add ${activeEdition.title} Videos',
                onPressed: openImport,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              EditionSelectorBar(appState: appState, compact: true),
              const SizedBox(height: 14),

              // "<N> Videos" + "Usually completed in X Days" (PrepLadder style)
              Text(
                '${allSubjectLectures.length} Videos',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 17,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Usually completed in ${subject.studyDays} Days',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Faculty intro row -> bottom sheet
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showFacultyBioModal(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      FacultyAvatar(
                        faculty: subject.faculty,
                        color: subject.color,
                        radius: 25,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Hi, I'm ${subject.faculty}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'KNOW MORE ABOUT ME >',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: openImport,
                        icon: const Icon(Icons.upload_file_rounded, size: 17),
                        label: Text('Add ${activeEdition.shortLabel}'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              if (_showSearch) ...[
                PrepSearchBar(
                  hintText: 'Search in ${subject.name}...',
                  onChanged: (v) => setState(() => _lectureQuery = v),
                ),
                const SizedBox(height: 12),
              ],

              // Status filter pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filterTabs.map((tab) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: PrepFilterPill(
                        label: tab,
                        selected: _statusFilter == tab,
                        onTap: () => setState(() => _statusFilter = tab),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),

              if (filtered.isEmpty)
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 40,
                          color: activeEdition.accentColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          allSubjectLectures.isEmpty
                              ? 'No ${activeEdition.title} videos in ${subject.name} yet'
                              : 'No lectures match "$_statusFilter"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Upload your ${activeEdition.title} files separately — PrepLadder 6.0 videos are isolated from ${activeEdition.title}.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: openImport,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(
                            'Upload ${activeEdition.shortLabel} Videos',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...grouped.entries.map((entry) {
                  final chapterKey = entry.key.trim().toLowerCase();
                  final hideHeader = chapterKey == subject.id.toLowerCase() ||
                      chapterKey == subject.name.toLowerCase();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!hideHeader)
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 4),
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color:
                                  Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                        ),
                      ...entry.value.map((lecture) {
                        final completed = appState.isVideoCompleted(lecture.id);
                        final savedSec =
                            appState.progressSecondsForVideo(lecture.id);
                        final isActive = !completed &&
                            appState.lastWatchedVideoId == lecture.id &&
                            savedSec > 0;
                        return _LectureTimelineRow(
                          number: numberOf[lecture.id] ?? 0,
                          lecture: lecture,
                          completed: completed,
                          savedSeconds: savedSec,
                          isActive: isActive,
                          isLast: numberOf[lecture.id] == filtered.length,
                          onTap: lecture.hasPlayableSource
                              ? () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => VideoPlayerScreen(
                                        appState: appState,
                                        lecture: lecture,
                                      ),
                                    ),
                                  )
                              : () => showVideoImportDialog(
                                    context,
                                    appState,
                                    preselectedEdition: activeEdition,
                                    preselectedSubjectId: subject.id,
                                  ),
                          manageMenu: lecture.sourceType ==
                                  VideoSourceType.localFile
                              ? PopupMenuButton<String>(
                                  tooltip: 'Manage video',
                                  icon: const Icon(Icons.more_vert_rounded,
                                      size: 20),
                                  onSelected: (action) async {
                                    if (action == 'remove') {
                                      await appState
                                          .removeImportedVideo(lecture.id);
                                    } else if (action.startsWith('move:')) {
                                      await appState.reassignVideoSubject(
                                        lecture.id,
                                        action.substring(5),
                                      );
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    ...FmgeSeedData.subjects.map(
                                      (s) => PopupMenuItem<String>(
                                        value: 'move:${s.id}',
                                        child: Text('Move to ${s.shortName}'),
                                      ),
                                    ),
                                    const PopupMenuDivider(),
                                    const PopupMenuItem<String>(
                                      value: 'remove',
                                      child: Text('Remove from Library'),
                                    ),
                                  ],
                                )
                              : null,
                        );
                      }),
                    ],
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

/// One lecture row in the PrepLadder subject-page style: a numbered circle
/// on a vertical timeline line, title + "5.0 • duration" meta, and a status
/// icon on the right (check = completed, blue pause = currently playing,
/// chevron = available, blue lock = no playable source yet).
class _LectureTimelineRow extends StatelessWidget {
  const _LectureTimelineRow({
    required this.number,
    required this.lecture,
    required this.completed,
    required this.savedSeconds,
    required this.isActive,
    required this.isLast,
    required this.onTap,
    this.manageMenu,
  });

  final int number;
  final VideoLecture lecture;
  final bool completed;
  final int savedSeconds;
  final bool isActive;
  final bool isLast;
  final VoidCallback onTap;
  final Widget? manageMenu;

  @override
  Widget build(BuildContext context) {
    final divider = Theme.of(context).dividerColor;
    final watchedMin = (savedSeconds / 60).floor();
    final leftMin = (lecture.durationMinutes - watchedMin)
        .clamp(1, lecture.durationMinutes);
    final meta = isActive
        ? '5.0 • $leftMin min left'
        : '5.0 • ${formatLectureDuration(lecture.durationMinutes)}'
            '${savedSeconds > 0 ? ' • At ${(savedSeconds ~/ 60).toString().padLeft(2, '0')}:${(savedSeconds % 60).toString().padLeft(2, '0')}' : ''}';

    final Widget statusIcon;
    if (completed) {
      statusIcon = CircleAvatar(
        radius: 16,
        backgroundColor: AppColors.emerald.withValues(alpha: 0.14),
        child:
            const Icon(Icons.check_rounded, size: 18, color: AppColors.emerald),
      );
    } else if (isActive) {
      statusIcon = const CircleAvatar(
        radius: 16,
        backgroundColor: AppColors.primary,
        child: Icon(Icons.pause_rounded, size: 18, color: Colors.white),
      );
    } else if (lecture.hasPlayableSource) {
      statusIcon = const Icon(Icons.chevron_right_rounded, size: 22);
    } else {
      statusIcon = CircleAvatar(
        radius: 16,
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        child:
            const Icon(Icons.lock_rounded, size: 16, color: AppColors.primary),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.10)
                        : Colors.transparent,
                    border: Border.all(
                      color: isActive ? AppColors.primary : divider,
                      width: 1.3,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isActive ? AppColors.primary : null,
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: divider),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lecture.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 14, color: AppColors.amber),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ?manageMenu,
                    statusIcon,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
