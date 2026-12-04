import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/video_import_dialog.dart';
import 'video_player_screen.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  SubjectPhase? _selectedPhase;
  PrepLadderEdition? _selectedEdition;
  String _query = '';
  String? _selectedSource;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final filteredSubjects = appState.subjects.where((s) {
      if (_selectedPhase != null && s.phase != _selectedPhase) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.toLowerCase();
        return s.name.toLowerCase().contains(q) ||
            s.faculty.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100 ? 3 : (width >= 700 ? 2 : 1);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search 19 FMGE subjects or faculty...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: appState.liveStatus ?? 'Refresh library',
                    onPressed: appState.liveRefreshing
                        ? null
                        : () => appState.refreshLiveLibrary(),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => showVideoImportDialog(context, appState),
                    icon: const Icon(Icons.video_call_rounded),
                    label: const Text('Add Videos'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (appState.sourceTabs.length > 1) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All Sources'),
                        selected: _selectedSource == null,
                        onSelected: (_) =>
                            setState(() => _selectedSource = null),
                      ),
                      const SizedBox(width: 8),
                      ...appState.sourceTabs.map(
                        (tab) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(tab),
                            selected: _selectedSource == tab,
                            onSelected: (_) =>
                                setState(() => _selectedSource = tab),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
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
                          onSelected: (_) =>
                              setState(() => _selectedPhase = phase),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Editions'),
                      selected: _selectedEdition == null,
                      onSelected: (_) =>
                          setState(() => _selectedEdition = null),
                    ),
                    const SizedBox(width: 8),
                    ...PrepLadderEdition.values.map(
                      (ed) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(ed.title),
                          selected: _selectedEdition == ed,
                          onSelected: (_) =>
                              setState(() => _selectedEdition = ed),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 152,
            ),
            itemCount: filteredSubjects.length,
            itemBuilder: (ctx, idx) {
              final subject = filteredSubjects[idx];
              final lectures = appState.lecturesForSubject(
                subject.id,
                edition: _selectedEdition,
                sourceTag: _selectedSource,
              );
              final completed =
                  appState.completedLecturesCountForSubject(subject.id);
              final playable = lectures.where((l) => l.hasPlayableSource).length;
              final progress =
                  lectures.isEmpty ? 0.0 : completed / lectures.length;

              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SubjectLecturesScreen(
                          appState: appState,
                          subject: subject,
                          editionFilter: _selectedEdition,
                          sourceFilter: _selectedSource,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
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
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    subject.faculty,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: subject.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '~${subject.weightageMarks} Qs',
                                style: TextStyle(
                                  color: subject.color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$playable videos • ${lectures.length} topics',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$completed/${lectures.length} done',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                color: subject.color,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SubjectLecturesScreen extends StatelessWidget {
  const SubjectLecturesScreen({
    super.key,
    required this.appState,
    required this.subject,
    this.editionFilter,
    this.sourceFilter,
  });

  final AppState appState;
  final FmgeSubject subject;
  final PrepLadderEdition? editionFilter;
  final String? sourceFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final lectures = appState.lecturesForSubject(
          subject.id,
          edition: editionFilter,
          sourceTag: sourceFilter,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(subject.name),
            actions: [
              IconButton(
                tooltip: 'Add Videos to ${subject.shortName}',
                onPressed: () => showVideoImportDialog(
                  context,
                  appState,
                  preselectedSubjectId: subject.id,
                ),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: subject.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(subject.icon, color: subject.color, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.faculty,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${subject.phase.label} • FMGE Weightage ~${subject.weightageMarks} Questions',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => showVideoImportDialog(
                          context,
                          appState,
                          preselectedSubjectId: subject.id,
                        ),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('Add Video'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...lectures.map((lecture) {
                final completed = appState.isVideoCompleted(lecture.id);
                final savedSec = appState.progressSecondsForVideo(lecture.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: completed
                            ? AppColors.emerald.withValues(alpha: 0.15)
                            : subject.color.withValues(alpha: 0.14),
                        child: Icon(
                          completed
                              ? Icons.check_rounded
                              : (lecture.hasPlayableSource
                                  ? Icons.play_arrow_rounded
                                  : Icons.video_file_outlined),
                          color: completed ? AppColors.emerald : subject.color,
                        ),
                      ),
                      title: Text(
                        lecture.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('${lecture.chapter} • ${lecture.durationMinutes} min'),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            children: [
                              Chip(
                                label: Text(lecture.edition.title),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(
                                  lecture.hasPlayableSource
                                      ? 'Video Ready'
                                      : 'Tap to Link Video',
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              if (savedSec > 0)
                                Chip(
                                  label: Text(
                                      'At ${(savedSec ~/ 60).toString().padLeft(2, '0')}:${(savedSec % 60).toString().padLeft(2, '0')}'),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                        ],
                      ),
                      trailing: lecture.sourceType == VideoSourceType.localFile
                          ? PopupMenuButton<String>(
                              onSelected: (action) async {
                                if (action == 'remove') {
                                  await appState.removeImportedVideo(lecture.id);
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
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VideoPlayerScreen(
                              appState: appState,
                              lecture: lecture,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
