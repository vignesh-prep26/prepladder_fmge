import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import '../widgets/video_import_dialog.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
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

        // Search + Add Videos bar
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ${activeEdition.title} Videos...',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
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
                onTap: () => _openBookmarksModal(context, appState),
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
          'Learning Modules (${activeEdition.title})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),

        ...ProfGroup.values.map((group) {
          final groupSubjects = filteredSubjects
              .where((s) => s.profGroup == group)
              .toList();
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
                        expanded
                            ? Icons.remove_rounded
                            : Icons.add_rounded,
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
                  final playable =
                      lectures.where((l) => l.hasPlayableSource).length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor:
                              subject.color.withValues(alpha: 0.14),
                          child: Icon(subject.icon, color: subject.color),
                        ),
                        title: Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${subject.faculty} • $playable ${activeEdition.shortLabel} videos ($completed/${lectures.length} done)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              ),
            ),
          ),
        ),
        _RevisionResourceTile(
          icon: Icons.hub_rounded,
          color: AppColors.emerald,
          title: 'Integrated Essentials',
          subtitle: 'A structured solution for connected clinical understanding',
          isNew: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar:
                    AppBar(title: const Text('Treasures & Integrated XI')),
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
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.14),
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
                    color: AppColors.amber,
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
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: s.color.withValues(alpha: 0.15),
              child: Icon(s.icon, color: s.color, size: 34),
            ),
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
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Got it'),
            ),
          ),
        ],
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
        final playableInEdition =
            allSubjectLectures.where((v) => v.hasPlayableSource).length;

        final filtered = allSubjectLectures.where((lec) {
          final completed = appState.isVideoCompleted(lec.id);
          final sec = appState.progressSecondsForVideo(lec.id);
          return switch (_statusFilter) {
            'Free' => lec.tags.contains('Free') || lec.hasPlayableSource,
            'Completed' => completed,
            'Not Started' => !completed && sec == 0,
            'Paused' => !completed && sec > 0,
            'Downloaded' => lec.hasPlayableSource,
            _ => true,
          };
        }).toList();

        // Group lectures by chapter preserving insertion order (#13-#41)
        final grouped = <String, List<VideoLecture>>{};
        for (final lec in filtered) {
          grouped.putIfAbsent(lec.chapter, () => []).add(lec);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('${subject.name} • ${activeEdition.shortLabel}'),
            actions: [
              IconButton(
                tooltip: 'Add ${activeEdition.title} Videos',
                onPressed: () => showVideoImportDialog(
                  context,
                  appState,
                  preselectedSubjectId: subject.id,
                  preselectedEdition: activeEdition,
                ),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              EditionSelectorBar(appState: appState, compact: true),
              const SizedBox(height: 12),

              // Subject + Faculty Card (#18 / #22)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${activeEdition.title} • $playableInEdition playable / ${allSubjectLectures.length} topics • Usually ${subject.studyDays} Days',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor:
                                subject.color.withValues(alpha: 0.14),
                            child: Icon(subject.icon,
                                color: subject.color, size: 28),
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
                                InkWell(
                                  onTap: () => _showFacultyBioModal(context),
                                  child: const Text(
                                    'KNOW MORE ABOUT ME >',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => showVideoImportDialog(
                              context,
                              appState,
                              preselectedSubjectId: subject.id,
                              preselectedEdition: activeEdition,
                            ),
                            icon: const Icon(Icons.upload_file_rounded,
                                size: 18),
                            label: Text('Add ${activeEdition.shortLabel}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Horizontal status filter tabs (#13-#41)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filterTabs.map((tab) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tab),
                        selected: _statusFilter == tab,
                        onSelected: (_) =>
                            setState(() => _statusFilter = tab),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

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
                          onPressed: () => showVideoImportDialog(
                            context,
                            appState,
                            preselectedSubjectId: subject.id,
                            preselectedEdition: activeEdition,
                          ),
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
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 8),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      ...entry.value.asMap().entries.map((indexed) {
                        final idx = indexed.key;
                        final lecture = indexed.value;
                        final completed = appState.isVideoCompleted(lecture.id);
                        final savedSec =
                            appState.progressSecondsForVideo(lecture.id);
                        final numLabel = lecture.orderIndex > 0
                            ? '${lecture.orderIndex}'
                            : '${idx + 1}';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              leading: SizedBox(
                                width: 32,
                                child: Center(
                                  child: Text(
                                    numLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                lecture.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 14, color: AppColors.amber),
                                  Text('5.0 • ${lecture.durationMinutes} min'),
                                  if (lecture.hasPlayableSource)
                                    const Text(
                                      'Ready',
                                      style: TextStyle(
                                        color: AppColors.emerald,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  if (savedSec > 0)
                                    Text(
                                      'At ${(savedSec ~/ 60).toString().padLeft(2, '0')}:${(savedSec % 60).toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: lecture.sourceType ==
                                      VideoSourceType.localFile
                                  ? PopupMenuButton<String>(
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
                                            child: Text(
                                                'Move to ${s.shortName}'),
                                          ),
                                        ),
                                        const PopupMenuDivider(),
                                        const PopupMenuItem<String>(
                                          value: 'remove',
                                          child: Text('Remove from Library'),
                                        ),
                                      ],
                                    )
                                  : CircleAvatar(
                                      radius: 17,
                                      backgroundColor: completed
                                          ? AppColors.emerald
                                              .withValues(alpha: 0.14)
                                          : AppColors.primary
                                              .withValues(alpha: 0.12),
                                      child: Icon(
                                        completed
                                            ? Icons.check_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 19,
                                        color: completed
                                            ? AppColors.emerald
                                            : AppColors.primary,
                                      ),
                                    ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => VideoPlayerScreen(
                                    appState: appState,
                                    lecture: lecture,
                                  ),
                                ),
                              ),
                            ),
                          ),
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
