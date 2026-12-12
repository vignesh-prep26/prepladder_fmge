import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'bookmarks_analytics_screen.dart';
import 'image_bank_prepai_screen.dart';
import 'live_classes_screen.dart';
import 'quiz_session_screen.dart';
import 'streaks_stats_screen.dart';
import 'tests_screen.dart';
import 'treasures_screen.dart';
import 'video_player_screen.dart';
import 'videos_screen.dart';

/// Original local-data feature screens that fill the PrepLadder-style flows
/// which previously had no destination: Daily Quiz, Downloads, Notes,
/// Custom Module, Leaderboard, Notifications, Search, Settings,
/// Refer & Earn, Support/Report, Plans, Blueprint, Compete and PYQ.
/// Everything here runs on the app's own local data only.

void _push(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

Widget _scaffold(String title, Widget body) {
  return Scaffold(
    appBar: AppBar(title: Text(title)),
    body: body,
  );
}

Widget _empty(String message, IconData icon) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// Deterministic "today" question set: same 10 questions all day,
/// a fresh set tomorrow.
List<McqQuestion> dailyQuizQuestions(AppState appState, {int count = 10}) {
  final pool = appState.activeEditionQuestions;
  if (pool.isEmpty) return const [];
  final now = DateTime.now();
  final daySeed = now.year * 372 + now.month * 31 + now.day;
  final start = daySeed % pool.length;
  final picked = <McqQuestion>[];
  for (var i = 0; i < pool.length && picked.length < count; i++) {
    picked.add(pool[(start + i * 7) % pool.length]);
  }
  return picked;
}

class DailyQuizScreen extends StatelessWidget {
  const DailyQuizScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final questions = dailyQuizQuestions(appState);
    return _scaffold(
      'Daily Quiz',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.today_rounded,
                    color: AppColors.primary, size: 36),
                title: const Text("Today's Daily Quiz"),
                subtitle: Text(
                    '${questions.length} questions • Goal ${appState.todayMcqCount}/${appState.dailyMcqGoal} MCQs today • ${appState.streakDays}-day streak'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: questions.isEmpty
                  ? null
                  : () => _push(
                        context,
                        QuizSessionScreen(
                          appState: appState,
                          title: 'Daily Quiz',
                          questions: questions,
                        ),
                      ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Daily Quiz'),
            ),
            const SizedBox(height: 16),
            const Text('In today\'s set',
                style: TextStyle(fontWeight: FontWeight.w700)),
            ...questions.map(
              (q) => ListTile(
                leading: Icon(FmgeSeedData.subjectById(q.subjectId).icon),
                title: Text(q.topic),
                subtitle: Text(FmgeSeedData.subjectById(q.subjectId).name),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _push(
                  context,
                  QuizSessionScreen(
                      appState: appState, title: q.topic, questions: [q]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Downloads',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final local = appState.allLectures
              .where((v) =>
                  v.sourceType == VideoSourceType.localFile &&
                  v.hasPlayableSource)
              .toList();
          final assets = appState.allLectures
              .where((v) =>
                  v.sourceType == VideoSourceType.asset && v.hasPlayableSource)
              .toList();
          if (local.isEmpty && assets.isEmpty) {
            return _empty(
              'No downloaded videos yet.\nImported local video files will appear here for offline watching.',
              Icons.download_for_offline_rounded,
            );
          }
          Widget section(String title, List<VideoLecture> items) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text('$title (${items.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  ...items.map(
                    (v) => ListTile(
                      leading: Icon(FmgeSeedData.subjectById(v.subjectId).icon,
                          color: FmgeSeedData.subjectById(v.subjectId).color),
                      title: Text(v.title),
                      subtitle: Text(
                          '${FmgeSeedData.subjectById(v.subjectId).name} • ${v.durationMinutes} min • Offline'),
                      trailing: const Icon(Icons.play_circle_fill_rounded,
                          color: AppColors.primary),
                      onTap: () => _push(context,
                          VideoPlayerScreen(appState: appState, lecture: v)),
                    ),
                  ),
                ],
              );
          return ListView(children: [
            if (local.isNotEmpty) section('On this device', local),
            if (assets.isNotEmpty) section('Bundled with app', assets),
          ]);
        },
      ),
    );
  }
}

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'My Notes',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final videoNotes = appState.allLectures
              .where((v) => appState.noteForVideo(v.id).trim().isNotEmpty)
              .toList();
          final mcqNotes = appState.allQuestions
              .where((q) => appState.noteForMcq(q.id).trim().isNotEmpty)
              .toList();
          if (videoNotes.isEmpty && mcqNotes.isEmpty) {
            return _empty(
              'No notes yet.\nAdd notes while watching a video or solving a question and they will collect here.',
              Icons.edit_note_rounded,
            );
          }
          return ListView(
            children: [
              if (videoNotes.isNotEmpty) ...[
                const ListTile(
                    title: Text('Video notes',
                        style: TextStyle(fontWeight: FontWeight.w700))),
                ...videoNotes.map(
                  (v) => ListTile(
                    leading: const Icon(Icons.ondemand_video_rounded),
                    title: Text(v.title),
                    subtitle: Text(appState.noteForVideo(v.id),
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _push(context,
                        VideoPlayerScreen(appState: appState, lecture: v)),
                  ),
                ),
              ],
              if (mcqNotes.isNotEmpty) ...[
                const ListTile(
                    title: Text('Question notes',
                        style: TextStyle(fontWeight: FontWeight.w700))),
                ...mcqNotes.map(
                  (q) => ListTile(
                    leading: const Icon(Icons.quiz_rounded),
                    title: Text(q.topic),
                    subtitle: Text(appState.noteForMcq(q.id),
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _push(
                        context,
                        QuizSessionScreen(
                            appState: appState,
                            title: q.topic,
                            questions: [q])),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class CustomModuleScreen extends StatefulWidget {
  const CustomModuleScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<CustomModuleScreen> createState() => _CustomModuleScreenState();
}

class _CustomModuleScreenState extends State<CustomModuleScreen> {
  final Set<String> _subjects = {};
  int _count = 20;
  bool _pyqOnly = false;
  bool _bookmarkedOnly = false;
  McqDifficulty? _difficulty;

  List<McqQuestion> get _pool {
    return widget.appState.activeEditionQuestions.where((q) {
      if (_subjects.isNotEmpty && !_subjects.contains(q.subjectId)) {
        return false;
      }
      if (_pyqOnly && !q.isPyq) return false;
      if (_bookmarkedOnly && !widget.appState.isMcqBookmarked(q.id)) {
        return false;
      }
      if (_difficulty != null && q.difficulty != _difficulty) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pool = _pool;
    return _scaffold(
      'Custom Module',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Pick subjects (none = all 19)',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.appState.subjects
                .map(
                  (s) => FilterChip(
                    label: Text(s.shortName),
                    selected: _subjects.contains(s.id),
                    onSelected: (sel) => setState(() =>
                        sel ? _subjects.add(s.id) : _subjects.remove(s.id)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('Questions',
              style: TextStyle(fontWeight: FontWeight.w700)),
          Wrap(
            spacing: 8,
            children: [10, 20, 30, 50, 100]
                .map(
                  (n) => ChoiceChip(
                    label: Text('$n'),
                    selected: _count == n,
                    onSelected: (_) => setState(() => _count = n),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('Difficulty',
              style: TextStyle(fontWeight: FontWeight.w700)),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _difficulty == null,
                onSelected: (_) => setState(() => _difficulty = null),
              ),
              ...McqDifficulty.values.map(
                (d) => ChoiceChip(
                  label: Text(d.label),
                  selected: _difficulty == d,
                  onSelected: (_) => setState(() => _difficulty = d),
                ),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('PYQ only'),
            value: _pyqOnly,
            onChanged: (v) => setState(() => _pyqOnly = v),
          ),
          SwitchListTile(
            title: const Text('Bookmarked only'),
            value: _bookmarkedOnly,
            onChanged: (v) => setState(() => _bookmarkedOnly = v),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: pool.isEmpty
                ? null
                : () {
                    final questions = pool.take(_count).toList();
                    _push(
                      context,
                      QuizSessionScreen(
                        appState: widget.appState,
                        title: 'Custom Module',
                        questions: questions,
                      ),
                    );
                  },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(pool.isEmpty
                ? 'No questions match'
                : 'Start Module (${pool.length} available)'),
          ),
        ],
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Leaderboard',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final results = [...appState.testResults]
            ..sort((a, b) => b.accuracyPercent.compareTo(a.accuracyPercent));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.emoji_events_rounded,
                          color: Colors.white)),
                  title: const Text('Your standing (this device)'),
                  subtitle: Text(
                      '${appState.streakDays}-day streak • ${appState.totalAttemptedMcqs} MCQs • ${appState.overallAccuracyPercent.toStringAsFixed(0)}% accuracy'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      _push(context, StreaksStatsScreen(appState: appState)),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Your best test scores',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              if (results.isEmpty)
                const ListTile(
                    title: Text('No tests attempted yet'),
                    subtitle: Text('Finish a mock test to appear here.'))
              else
                ...results.take(10).toList().asMap().entries.map(
                      (e) => ListTile(
                        leading: CircleAvatar(child: Text('${e.key + 1}')),
                        title: Text(e.value.testTitle),
                        subtitle: Text(
                            '${e.value.correctCount}/${e.value.totalQuestions} correct'),
                        trailing: Text(
                            '${e.value.accuracyPercent.toStringAsFixed(0)}%',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        onTap: () =>
                            _push(context, TestsScreen(appState: appState)),
                      ),
                    ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () =>
                    _push(context, CompeteScreen(appState: appState)),
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('Compete: timed PYQ challenge'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CompeteScreen extends StatelessWidget {
  const CompeteScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final pyqs = appState.activeEditionQuestions.where((q) => q.isPyq).toList();
    return _scaffold(
      'Compete',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading:
                  Icon(Icons.bolt_rounded, color: AppColors.primary, size: 36),
              title: Text('Timed PYQ Challenge'),
              subtitle: Text(
                  'Beat your own best score. Exam mode: answers lock in, solutions at the end.'),
            ),
          ),
          const SizedBox(height: 12),
          ...[10, 20, 30].map(
            (n) => Card(
              child: ListTile(
                leading: const Icon(Icons.timer_rounded),
                title: Text('$n questions • $n minutes pace'),
                subtitle: Text('${pyqs.length} PYQs available'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: pyqs.isEmpty
                    ? null
                    : () => _push(
                          context,
                          QuizSessionScreen(
                            appState: appState,
                            title: 'Compete • $n PYQs',
                            questions: pyqs.take(n).toList(),
                            examMode: true,
                          ),
                        ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                _push(context, LeaderboardScreen(appState: appState)),
            icon: const Icon(Icons.leaderboard_rounded),
            label: const Text('See leaderboard'),
          ),
        ],
      ),
    );
  }
}

class PyqScreen extends StatelessWidget {
  const PyqScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final pyqs = appState.activeEditionQuestions.where((q) => q.isPyq).toList();
    return _scaffold(
      "PYQ's",
      ListView(
        children: [
          ListTile(
            leading:
                const Icon(Icons.history_edu_rounded, color: AppColors.primary),
            title: Text('All PYQs (${pyqs.length})'),
            subtitle: const Text('Previous year questions, all subjects'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: pyqs.isEmpty
                ? null
                : () => _push(
                      context,
                      QuizSessionScreen(
                          appState: appState,
                          title: 'All PYQs',
                          questions: pyqs),
                    ),
          ),
          const Divider(),
          ...appState.subjects.map((s) {
            final qs = pyqs.where((q) => q.subjectId == s.id).toList();
            return ListTile(
              leading: Icon(s.icon, color: s.color),
              title: Text(s.name),
              subtitle: Text('${qs.length} PYQs'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: qs.isEmpty
                  ? null
                  : () => _push(
                        context,
                        QuizSessionScreen(
                            appState: appState,
                            title: '${s.name} PYQs',
                            questions: qs),
                      ),
            );
          }),
        ],
      ),
    );
  }
}

class BlueprintScreen extends StatelessWidget {
  const BlueprintScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final subjects = [...appState.subjects]
      ..sort((a, b) => b.weightageMarks.compareTo(a.weightageMarks));
    return _scaffold(
      'Blueprint',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Subject weightage blueprint — tap a subject to practise its questions, or open its lectures.',
          ),
          const SizedBox(height: 12),
          ...subjects.map((s) {
            final qs = appState.activeEditionQuestions
                .where((q) => q.subjectId == s.id)
                .toList();
            final treasures = appState.activeEditionTreasures
                .where((t) => t.subjectId == s.id)
                .length;
            final accuracy = appState.subjectAccuracyPercent(s.id);
            return Card(
              child: ListTile(
                leading: Icon(s.icon, color: s.color, size: 32),
                title: Text(s.name),
                subtitle: Text(
                    '~${s.weightageMarks} marks • ${qs.length} MCQs • $treasures treasures • ${accuracy.toStringAsFixed(0)}% accuracy'),
                trailing: IconButton(
                  icon: const Icon(Icons.ondemand_video_rounded),
                  tooltip: 'Lectures',
                  onPressed: () => _push(
                      context,
                      SubjectLecturesScreen(
                          appState: appState,
                          subject: s,
                          editionFilter: appState.selectedEdition)),
                ),
                onTap: qs.isEmpty
                    ? null
                    : () => _push(
                          context,
                          QuizSessionScreen(
                              appState: appState,
                              title: '${s.name} Blueprint',
                              questions: qs),
                        ),
              ),
            );
          }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                _push(context, TreasuresScreen(appState: appState)),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('High-yield treasures'),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Notifications',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final items = <(IconData, String, String, VoidCallback)>[
            (
              Icons.local_fire_department_rounded,
              '${appState.streakDays}-day streak',
              appState.todayMcqCount >= appState.dailyMcqGoal
                  ? 'Daily goal complete. Keep it burning!'
                  : '${appState.todayMcqCount}/${appState.dailyMcqGoal} MCQs today — finish your goal.',
              () => _push(context, DailyQuizScreen(appState: appState)),
            ),
            (
              Icons.style_rounded,
              '${appState.sparkDueCount} SPARK cards due',
              'Review flashcards before you forget them.',
              () => _push(context,
                  TreasuresScreen(appState: appState, initialModeIndex: 1)),
            ),
            (
              Icons.event_rounded,
              '${appState.daysRemainingForExam} days to exam',
              'Goal: ${appState.selectedGoal} • ${appState.selectedEdition.title}',
              () => _push(context, TestsScreen(appState: appState)),
            ),
            (
              Icons.live_tv_rounded,
              'Live classes',
              '${appState.activeEditionLiveSessions.length} sessions in your batch schedule.',
              () => _push(context, LiveClassesScreen(appState: appState)),
            ),
            (
              Icons.bookmark_rounded,
              '${appState.bookmarkedMcqIds.length} bookmarked questions',
              'Revise your saved questions and error file.',
              () =>
                  _push(context, BookmarksAnalyticsScreen(appState: appState)),
            ),
          ];
          return ListView(
            children: items
                .map(
                  (it) => ListTile(
                    leading: Icon(it.$1, color: AppColors.primary),
                    title: Text(it.$2),
                    subtitle: Text(it.$3),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: it.$4,
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final appState = widget.appState;
    final videos = q.isEmpty
        ? <VideoLecture>[]
        : appState.allLectures
            .where((v) =>
                v.title.toLowerCase().contains(q) ||
                v.chapter.toLowerCase().contains(q) ||
                v.faculty.toLowerCase().contains(q))
            .take(20)
            .toList();
    final questions = q.isEmpty
        ? <McqQuestion>[]
        : appState.allQuestions
            .where((x) =>
                x.topic.toLowerCase().contains(q) ||
                x.stem.toLowerCase().contains(q))
            .take(20)
            .toList();
    final subjects = q.isEmpty
        ? <FmgeSubject>[]
        : appState.subjects
            .where((s) =>
                s.name.toLowerCase().contains(q) ||
                s.keywords.any((k) => k.contains(q)))
            .toList();
    final treasures = q.isEmpty
        ? <TreasureCard>[]
        : appState.allTreasures
            .where((t) => t.title.toLowerCase().contains(q))
            .take(10)
            .toList();

    return _scaffold(
      'Search',
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search videos, QBank, subjects & more',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? _empty(
                    'Type to search across videos, questions,\nsubjects and treasures.',
                    Icons.search_rounded)
                : ListView(
                    children: [
                      if (subjects.isNotEmpty) ...[
                        const ListTile(
                            title: Text('Subjects',
                                style: TextStyle(fontWeight: FontWeight.w700))),
                        ...subjects.map(
                          (s) => ListTile(
                            leading: Icon(s.icon, color: s.color),
                            title: Text(s.name),
                            subtitle: Text(s.faculty),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _push(
                                context,
                                SubjectLecturesScreen(
                                    appState: appState,
                                    subject: s,
                                    editionFilter: appState.selectedEdition)),
                          ),
                        ),
                      ],
                      if (videos.isNotEmpty) ...[
                        const ListTile(
                            title: Text('Videos',
                                style: TextStyle(fontWeight: FontWeight.w700))),
                        ...videos.map(
                          (v) => ListTile(
                            leading: const Icon(Icons.play_circle_rounded),
                            title: Text(v.title),
                            subtitle: Text(
                                '${FmgeSeedData.subjectById(v.subjectId).name} • ${v.durationMinutes} min'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _push(
                                context,
                                VideoPlayerScreen(
                                    appState: appState, lecture: v)),
                          ),
                        ),
                      ],
                      if (questions.isNotEmpty) ...[
                        const ListTile(
                            title: Text('Questions',
                                style: TextStyle(fontWeight: FontWeight.w700))),
                        ...questions.map(
                          (x) => ListTile(
                            leading: const Icon(Icons.quiz_rounded),
                            title: Text(x.topic),
                            subtitle: Text(x.stem,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _push(
                                context,
                                QuizSessionScreen(
                                    appState: appState,
                                    title: x.topic,
                                    questions: [x])),
                          ),
                        ),
                      ],
                      if (treasures.isNotEmpty) ...[
                        const ListTile(
                            title: Text('Treasures',
                                style: TextStyle(fontWeight: FontWeight.w700))),
                        ...treasures.map(
                          (t) => ListTile(
                            leading: const Icon(Icons.auto_awesome_rounded),
                            title: Text(t.title),
                            subtitle: Text(
                                FmgeSeedData.subjectById(t.subjectId).name),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _push(
                                context, TreasuresScreen(appState: appState)),
                          ),
                        ),
                      ],
                      if (subjects.isEmpty &&
                          videos.isEmpty &&
                          questions.isEmpty &&
                          treasures.isEmpty)
                        ListTile(title: Text('No results for "$_query"')),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Settings',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) => ListView(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_rounded),
              title: const Text('Dark mode'),
              value: appState.isDarkMode,
              onChanged: (_) => appState.toggleDarkMode(),
            ),
            ListTile(
              leading: const Icon(Icons.flag_rounded),
              title: const Text('Goal'),
              subtitle: Text(
                  '${appState.selectedGoal} • ${appState.selectedEdition.title}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, PlansScreen(appState: appState)),
            ),
            ListTile(
              leading: const Icon(Icons.today_rounded),
              title: const Text('Daily MCQ goal'),
              subtitle: Text('${appState.dailyMcqGoal} questions/day'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final picked = await showDialog<int>(
                  context: context,
                  builder: (ctx) => SimpleDialog(
                    title: const Text('Daily MCQ goal'),
                    children: [10, 20, 30, 50, 100]
                        .map((n) => SimpleDialogOption(
                              onPressed: () => Navigator.of(ctx).pop(n),
                              child: Text('$n questions/day'),
                            ))
                        .toList(),
                  ),
                );
                if (picked != null) {
                  await appState.updateExamSettings(dailyGoal: picked);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_rounded),
              title: const Text('Exam date'),
              subtitle: Text(
                  '${appState.examDate.day}/${appState.examDate.month}/${appState.examDate.year} • ${appState.daysRemainingForExam} days left'),
              trailing: const Icon(Icons.chevron_right_rounded),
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
            ListTile(
              leading: const Icon(Icons.palette_rounded),
              title: const Text('Appearance & data'),
              subtitle: const Text('Theme, sync, updates, reset'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(
                  context,
                  Scaffold(
                    appBar: AppBar(
                        title: const Text('Analytics, Bookmarks & Settings')),
                    body: BookmarksAnalyticsScreen(appState: appState),
                  )),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_rounded),
              title: const Text('Notifications'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  _push(context, NotificationsScreen(appState: appState)),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent_rounded),
              title: const Text('Contact us / Report an issue'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, SupportScreen(appState: appState)),
            ),
          ],
        ),
      ),
    );
  }
}

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Plans',
      ListenableBuilder(
        listenable: appState,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.workspace_premium_rounded,
                    color: AppColors.amber, size: 36),
                title: Text('${appState.selectedGoal} • Free Plan'),
                subtitle: Text(
                    '${appState.selectedEdition.title} • All offline modules unlocked on this device.'),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Switch edition',
                style: TextStyle(fontWeight: FontWeight.w700)),
            ...PrepLadderEdition.values.map(
              (ed) => ListTile(
                leading: Icon(
                  ed == appState.selectedEdition
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: ed.accentColor,
                ),
                title: Text(ed.title),
                subtitle: Text(ed.tagline),
                onTap: () => appState.setEdition(ed),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  _push(context, ReferEarnScreen(appState: appState)),
              icon: const Icon(Icons.card_giftcard_rounded),
              label: const Text('Refer & Earn'),
            ),
          ],
        ),
      ),
    );
  }
}

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key, required this.appState});
  final AppState appState;

  static const String code = 'PREP-FMGE';

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Refer & Earn',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.card_giftcard_rounded,
                  color: AppColors.primary, size: 40),
              title: Text('Invite your friends'),
              subtitle: Text(
                  'Share your referral code. Friends enter it when they start their FMGE prep.'),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Your referral code'),
              subtitle: const Text(code,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              trailing: IconButton(
                icon: const Icon(Icons.copy_rounded),
                tooltip: 'Copy code',
                onPressed: () async {
                  await Clipboard.setData(const ClipboardData(text: code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Referral code copied')),
                    );
                  }
                },
              ),
              onTap: () async {
                await Clipboard.setData(const ClipboardData(text: code));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Referral code copied')),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(
                  text:
                      'Join me for FMGE prep! Use my referral code PREP-FMGE'));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Invite message copied — paste it in WhatsApp or any app')),
                );
              }
            },
            icon: const Icon(Icons.share_rounded),
            label: const Text('Copy invite message'),
          ),
        ],
      ),
    );
  }
}

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _controller = TextEditingController();
  List<String> _reports = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _reports = prefs.getStringList('issue_reports') ?? []);
    }
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final entry = '${DateTime.now().toIso8601String()} — $text';
    final updated = [entry, ..._reports];
    await prefs.setStringList('issue_reports', updated);
    _controller.clear();
    if (mounted) {
      setState(() => _reports = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue saved. Thank you!')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      'Contact Us',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.support_agent_rounded,
                  color: AppColors.primary, size: 36),
              title: Text('Support & study guidance'),
              subtitle: Text(
                  'Describe your issue below. Reports are saved on this device.'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'What went wrong? Which screen?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Submit report'),
          ),
          const SizedBox(height: 16),
          if (_reports.isNotEmpty) ...[
            const Text('Your saved reports',
                style: TextStyle(fontWeight: FontWeight.w700)),
            ..._reports.map(
              (r) => ListTile(
                leading: const Icon(Icons.report_problem_rounded),
                title: Text(r),
                trailing: IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: 'Copy report',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: r));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Report copied')),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _push(
                context,
                ImageBankPrepAiScreen(
                    appState: widget.appState, initialTabIndex: 1)),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Ask PrepAI helper'),
          ),
        ],
      ),
    );
  }
}
