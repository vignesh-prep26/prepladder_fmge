import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../services/stream_library_service.dart';
import '../services/folder_scanner_stub.dart'
    if (dart.library.io) '../services/folder_scanner_io.dart';

class AppState extends ChangeNotifier {
  AppState({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  static const _kDarkMode = 'dark_mode';
  static const _kSelectedEdition = 'selected_edition';
  static const _kExamDate = 'exam_date';
  static const _kDailyGoal = 'daily_goal';
  static const _kStreakDays = 'streak_days';
  static const _kLastVideoId = 'last_video_id';
  static const _kImportedVideos = 'imported_videos';
  static const _kVideoProgress = 'video_progress';
  static const _kCompletedVideos = 'completed_videos';
  static const _kVideoNotes = 'video_notes';
  static const _kVideoBookmarks = 'video_bookmarks';
  static const _kMcqAttempts = 'mcq_attempts';
  static const _kBookmarkedMcqs = 'bookmarked_mcqs';
  static const _kMcqNotes = 'mcq_notes';
  static const _kTestResults = 'test_results';
  static const _kBookmarkedTreasures = 'bookmarked_treasures';
  static const _kCustomTreasures = 'custom_treasures';
  static const _kUpdateManifestUrl = 'update_manifest_url';
  static const _kLibraryKey = 'library_key';

  static const Set<String> supportedVideoExtensions = {
    '.mp4',
    '.mkv',
    '.mov',
    '.webm',
    '.avi',
    '.m4v',
  };

  bool _isDarkMode = false;
  PrepLadderEdition _selectedEdition = PrepLadderEdition.v6;
  DateTime _examDate = DateTime.now().add(const Duration(days: 65));
  int _dailyMcqGoal = 50;
  int _streakDays = 7;
  String? _lastWatchedVideoId;

  final List<VideoLecture> _catalogVideos = [];
  final List<VideoLecture> _liveVideos = [];
  String _libraryKey = '';
  bool _liveLoaded = false;
  bool _liveRefreshing = false;
  String? _liveStatus;
  final List<VideoLecture> _importedVideos = [];
  final Map<String, int> _videoProgressSeconds = {};
  final Set<String> _completedVideoIds = {};
  final Map<String, String> _videoNotes = {};
  final List<VideoBookmark> _videoBookmarks = [];

  final Map<String, McqAttempt> _mcqAttempts = {};
  final Set<String> _bookmarkedMcqIds = {};
  final Map<String, String> _mcqNotes = {};
  final List<TestResult> _testResults = [];
  final Set<String> _bookmarkedTreasureIds = {};
  final List<TreasureCard> _customTreasures = [];
  String _updateManifestUrl =
      'https://raw.githubusercontent.com/vignesh-prep26/prepladder_fmge/main/version.json';

  bool get isDarkMode => _isDarkMode;
  PrepLadderEdition get selectedEdition => _selectedEdition;
  DateTime get examDate => _examDate;
  int get dailyMcqGoal => _dailyMcqGoal;
  int get streakDays => _streakDays;
  String? get lastWatchedVideoId => _lastWatchedVideoId;
  String get updateManifestUrl => _updateManifestUrl;

  int get daysRemainingForExam {
    final diff = _examDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  List<FmgeSubject> get subjects => FmgeSeedData.subjects;
  List<McqQuestion> get allQuestions => FmgeSeedData.questions;
  List<MockTest> get allTests => FmgeSeedData.mockTests;
  List<TreasureCard> get allTreasures => [
        ..._customTreasures,
        ...FmgeSeedData.treasures,
      ];

  List<VideoLecture> get allLectures {
    // Combine imported/bundled real videos with starter syllabus placeholders
    // (hiding placeholder lectures for subjects only if user prefers? No, keep both clearly labeled!)
    return [
      ..._importedVideos,
      ...(_liveLoaded ? _liveVideos : _catalogVideos),
      ...FmgeSeedData.starterLectures,
    ];
  }

  List<VideoLecture> get playableLectures =>
      allLectures.where((v) => v.hasPlayableSource).toList();

  String get libraryKey => _libraryKey;
  bool get hasLibraryKey => _libraryKey.isNotEmpty;

  String playableUrl(VideoLecture v) =>
      StreamSource.withKey(v.sourcePath, _libraryKey);

  Future<void> setLibraryKey(String key) async {
    _libraryKey = key.trim();
    await _prefs?.setString(_kLibraryKey, _libraryKey);
    notifyListeners();
    refreshLiveLibrary();
  }

  bool get liveRefreshing => _liveRefreshing;
  String? get liveStatus => _liveStatus;
  List<String> get sourceTabs => kStreamSources.map((e) => e.tabLabel).toList();

  /// Fetches the live video list from every streamer source. Safe to call
  /// repeatedly; falls back to the bundled catalog if nothing loads.
  Future<void> refreshLiveLibrary() async {
    if (_liveRefreshing) return;
    if (_libraryKey.isEmpty) {
      _liveStatus = 'Enter your library key in Me > Settings to load videos.';
      notifyListeners();
      return;
    }
    _liveRefreshing = true;
    _liveStatus = 'Updating library...';
    notifyListeners();
    final known = {for (final v in _catalogVideos) v.id: v};
    final faculty = {for (final sub in FmgeSeedData.subjects) sub.id: sub.faculty};
    final fresh = <VideoLecture>[];
    var failed = 0;
    for (final source in kStreamSources) {
      try {
        fresh.addAll(await StreamLibraryService.fetch(source, _libraryKey,
            known: known, subjectFaculty: faculty));
      } catch (_) {
        failed++;
      }
    }
    if (fresh.isNotEmpty) {
      _liveVideos
        ..clear()
        ..addAll(fresh);
      _liveLoaded = true;
      _liveStatus = failed == 0
          ? 'Library up to date (${fresh.length} videos)'
          : 'Some libraries could not load';
    } else {
      _liveStatus = 'Could not reach the library server. Showing saved list.';
    }
    _liveRefreshing = false;
    notifyListeners();
  }

  List<VideoLecture> lecturesForSubject(
    String subjectId, {
    PrepLadderEdition? edition,
    String? sourceTag,
  }) {
    return allLectures.where((v) {
      if (v.subjectId != subjectId) return false;
      if (sourceTag != null && !v.tags.contains(sourceTag)) return false;
      if (edition != null && v.edition != edition) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  List<VideoLecture> lecturesForEdition(PrepLadderEdition edition) {
    return allLectures.where((v) => v.edition == edition).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  VideoLecture? get continueWatchingLecture {
    if (_lastWatchedVideoId != null) {
      for (final v in allLectures) {
        if (v.id == _lastWatchedVideoId) return v;
      }
    }
    if (playableLectures.isNotEmpty) return playableLectures.first;
    return allLectures.isNotEmpty ? allLectures.first : null;
  }

  int progressSecondsForVideo(String videoId) =>
      _videoProgressSeconds[videoId] ?? 0;

  bool isVideoCompleted(String videoId) => _completedVideoIds.contains(videoId);
  String noteForVideo(String videoId) => _videoNotes[videoId] ?? '';
  List<VideoBookmark> bookmarksForVideo(String videoId) =>
      _videoBookmarks.where((b) => b.videoId == videoId).toList()
        ..sort((a, b) => a.timestampSeconds.compareTo(b.timestampSeconds));
  List<VideoBookmark> get allVideoBookmarks =>
      List.unmodifiable(_videoBookmarks);

  McqAttempt? attemptForQuestion(String questionId) => _mcqAttempts[questionId];
  bool isMcqBookmarked(String questionId) =>
      _bookmarkedMcqIds.contains(questionId);
  Set<String> get bookmarkedMcqIds => Set.unmodifiable(_bookmarkedMcqIds);
  String noteForMcq(String questionId) => _mcqNotes[questionId] ?? '';

  List<TestResult> get testResults => List.unmodifiable(_testResults);

  bool isTreasureBookmarked(String id) => _bookmarkedTreasureIds.contains(id);
  Set<String> get bookmarkedTreasureIds =>
      Set.unmodifiable(_bookmarkedTreasureIds);

  int get totalAttemptedMcqs => _mcqAttempts.length;
  int get totalCorrectMcqs =>
      _mcqAttempts.values.where((a) => a.isCorrect).length;
  double get overallAccuracyPercent => totalAttemptedMcqs == 0
      ? 0
      : (totalCorrectMcqs / totalAttemptedMcqs) * 100;

  int get todayMcqCount {
    final now = DateTime.now();
    return _mcqAttempts.values.where((a) {
      return a.attemptedAt.year == now.year &&
          a.attemptedAt.month == now.month &&
          a.attemptedAt.day == now.day;
    }).length;
  }

  int completedLecturesCountForSubject(String subjectId) {
    return lecturesForSubject(subjectId)
        .where((v) => _completedVideoIds.contains(v.id))
        .length;
  }

  double subjectAccuracyPercent(String subjectId) {
    final subjectQs =
        allQuestions.where((q) => q.subjectId == subjectId).toList();
    var attempted = 0;
    var correct = 0;
    for (final q in subjectQs) {
      final a = _mcqAttempts[q.id];
      if (a != null) {
        attempted++;
        if (a.isCorrect) correct++;
      }
    }
    if (attempted == 0) return 0;
    return (correct / attempted) * 100;
  }

  int subjectAttemptedCount(String subjectId) {
    return allQuestions
        .where((q) => q.subjectId == subjectId && _mcqAttempts.containsKey(q.id))
        .length;
  }

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    _loadFromPrefs();
    await _loadBundledVideoCatalog();
    notifyListeners();
    refreshLiveLibrary();
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    _isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    _selectedEdition =
        PrepLadderEdition.fromId(prefs.getString(_kSelectedEdition));
    final examStr = prefs.getString(_kExamDate);
    if (examStr != null) {
      _examDate = DateTime.tryParse(examStr) ?? _examDate;
    }
    _dailyMcqGoal = prefs.getInt(_kDailyGoal) ?? 50;
    _streakDays = prefs.getInt(_kStreakDays) ?? 7;
    _lastWatchedVideoId = prefs.getString(_kLastVideoId);

    final importedRaw = prefs.getString(_kImportedVideos);
    if (importedRaw != null) {
      final decoded = jsonDecode(importedRaw) as List<dynamic>;
      _importedVideos
        ..clear()
        ..addAll(decoded.map(
            (e) => VideoLecture.fromJson(e as Map<String, dynamic>)));
    }

    final progRaw = prefs.getString(_kVideoProgress);
    if (progRaw != null) {
      final decoded = jsonDecode(progRaw) as Map<String, dynamic>;
      _videoProgressSeconds
        ..clear()
        ..addAll(decoded.map((k, v) => MapEntry(k, (v as num).toInt())));
    }

    _completedVideoIds
      ..clear()
      ..addAll(prefs.getStringList(_kCompletedVideos) ?? const []);

    final notesRaw = prefs.getString(_kVideoNotes);
    if (notesRaw != null) {
      final decoded = jsonDecode(notesRaw) as Map<String, dynamic>;
      _videoNotes
        ..clear()
        ..addAll(decoded.map((k, v) => MapEntry(k, v.toString())));
    }

    final bmRaw = prefs.getString(_kVideoBookmarks);
    if (bmRaw != null) {
      final decoded = jsonDecode(bmRaw) as List<dynamic>;
      _videoBookmarks
        ..clear()
        ..addAll(decoded.map(
            (e) => VideoBookmark.fromJson(e as Map<String, dynamic>)));
    }

    final mcqRaw = prefs.getString(_kMcqAttempts);
    if (mcqRaw != null) {
      final decoded = jsonDecode(mcqRaw) as Map<String, dynamic>;
      _mcqAttempts
        ..clear()
        ..addAll(decoded.map((k, v) =>
            MapEntry(k, McqAttempt.fromJson(v as Map<String, dynamic>))));
    }

    _bookmarkedMcqIds
      ..clear()
      ..addAll(prefs.getStringList(_kBookmarkedMcqs) ?? const []);

    final mcqNotesRaw = prefs.getString(_kMcqNotes);
    if (mcqNotesRaw != null) {
      final decoded = jsonDecode(mcqNotesRaw) as Map<String, dynamic>;
      _mcqNotes
        ..clear()
        ..addAll(decoded.map((k, v) => MapEntry(k, v.toString())));
    }

    final testsRaw = prefs.getString(_kTestResults);
    if (testsRaw != null) {
      final decoded = jsonDecode(testsRaw) as List<dynamic>;
      _testResults
        ..clear()
        ..addAll(decoded.map(
            (e) => TestResult.fromJson(e as Map<String, dynamic>)));
    }

    _bookmarkedTreasureIds
      ..clear()
      ..addAll(prefs.getStringList(_kBookmarkedTreasures) ?? const []);

    _updateManifestUrl = prefs.getString(_kUpdateManifestUrl) ?? _updateManifestUrl;
    _libraryKey = prefs.getString(_kLibraryKey) ?? '';

    final customTrRaw = prefs.getString(_kCustomTreasures);
    if (customTrRaw != null) {
      final decoded = jsonDecode(customTrRaw) as List<dynamic>;
      _customTreasures
        ..clear()
        ..addAll(decoded.map(
            (e) => TreasureCard.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> _loadBundledVideoCatalog() async {
    try {
      final jsonStr =
          await rootBundle.loadString('assets/data/video_catalog.json');
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      final rawList = (decoded['videos'] as List<dynamic>?) ?? const [];
      _catalogVideos
        ..clear()
        ..addAll(rawList.map((e) => VideoLecture.fromJson(
                e as Map<String, dynamic>)
            .copyWith(tags: [kStreamSources.first.tabLabel])));
    } catch (_) {
      // Optional asset catalog may be empty or absent during tests.
    }
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _prefs?.setBool(_kDarkMode, _isDarkMode);
    notifyListeners();
  }

  Future<void> setEdition(PrepLadderEdition edition) async {
    if (_selectedEdition == edition) return;
    _selectedEdition = edition;
    await _prefs?.setString(_kSelectedEdition, edition.id);
    notifyListeners();
  }

  Future<void> setUpdateManifestUrl(String url) async {
    _updateManifestUrl = url.trim();
    await _prefs?.setString(_kUpdateManifestUrl, _updateManifestUrl);
    notifyListeners();
  }

  Future<void> updateExamSettings({
    DateTime? examDate,
    int? dailyGoal,
  }) async {
    if (examDate != null) {
      _examDate = examDate;
      await _prefs?.setString(_kExamDate, examDate.toIso8601String());
    }
    if (dailyGoal != null) {
      _dailyMcqGoal = dailyGoal;
      await _prefs?.setInt(_kDailyGoal, dailyGoal);
    }
    notifyListeners();
  }

  Future<int> importVideoFiles(
    List<String> filePaths, {
    String? overrideSubjectId,
    String? chapterName,
    PrepLadderEdition? edition,
  }) async {
    var addedCount = 0;
    final existingPaths = _importedVideos.map((v) => v.sourcePath).toSet();
    final targetEdition = edition ?? _selectedEdition;

    for (final rawPath in filePaths) {
      final ext = _fileExtension(rawPath);
      if (!supportedVideoExtensions.contains(ext)) continue;
      if (existingPaths.contains(rawPath)) continue;

      final subjectId = overrideSubjectId ??
          FmgeSeedData.detectSubjectIdFromPath(rawPath);
      final subject = FmgeSeedData.subjectById(subjectId);
      final baseName = _baseNameWithoutExtension(rawPath);
      final cleanTitle = baseName.replaceAll(RegExp(r'[_-]+'), ' ').trim();
      final parentFolder = _parentFolderName(rawPath);

      final lecture = VideoLecture(
        id: 'imp_${DateTime.now().microsecondsSinceEpoch}_$addedCount',
        subjectId: subjectId,
        chapter: chapterName?.trim().isNotEmpty == true
            ? chapterName!.trim()
            : (parentFolder.isNotEmpty ? parentFolder : 'Imported Lectures'),
        title: cleanTitle.isNotEmpty ? cleanTitle : 'FMGE Video Lecture',
        faculty: subject.faculty,
        durationMinutes: 40,
        sourceType: VideoSourceType.localFile,
        sourcePath: rawPath,
        edition: targetEdition,
        isHighYield: true,
        tags: ['Local Video', targetEdition.shortLabel],
        orderIndex: _importedVideos.length + addedCount,
      );

      _importedVideos.add(lecture);
      existingPaths.add(rawPath);
      addedCount++;
    }

    if (addedCount > 0) {
      await _saveImportedVideos();
      notifyListeners();
    }
    return addedCount;
  }

  Future<int> scanFolderForVideos(
    String folderPath, {
    String? overrideSubjectId,
    PrepLadderEdition? edition,
  }) async {
    final foundPaths = await scanVideoPathsInFolder(
      folderPath,
      supportedVideoExtensions,
    );
    return importVideoFiles(
      foundPaths,
      overrideSubjectId: overrideSubjectId,
      edition: edition,
    );
  }

  Future<void> removeImportedVideo(String videoId) async {
    _importedVideos.removeWhere((v) => v.id == videoId);
    await _saveImportedVideos();
    notifyListeners();
  }

  Future<void> reassignVideoSubject(String videoId, String subjectId) async {
    final idx = _importedVideos.indexWhere((v) => v.id == videoId);
    if (idx == -1) return;
    final subject = FmgeSeedData.subjectById(subjectId);
    _importedVideos[idx] = _importedVideos[idx].copyWith(
      subjectId: subjectId,
      faculty: subject.faculty,
    );
    await _saveImportedVideos();
    notifyListeners();
  }

  Future<void> _saveImportedVideos() async {
    final encoded =
        jsonEncode(_importedVideos.map((v) => v.toJson()).toList());
    await _prefs?.setString(_kImportedVideos, encoded);
  }

  Future<void> saveVideoProgress(String videoId, int seconds) async {
    _lastWatchedVideoId = videoId;
    _videoProgressSeconds[videoId] = seconds;
    await _prefs?.setString(_kLastVideoId, videoId);
    await _prefs?.setString(
        _kVideoProgress, jsonEncode(_videoProgressSeconds));
    notifyListeners();
  }

  Future<void> toggleVideoCompleted(String videoId) async {
    if (_completedVideoIds.contains(videoId)) {
      _completedVideoIds.remove(videoId);
    } else {
      _completedVideoIds.add(videoId);
    }
    await _prefs?.setStringList(
        _kCompletedVideos, _completedVideoIds.toList());
    notifyListeners();
  }

  Future<void> saveVideoNote(String videoId, String note) async {
    _videoNotes[videoId] = note;
    await _prefs?.setString(_kVideoNotes, jsonEncode(_videoNotes));
    notifyListeners();
  }

  Future<void> addVideoBookmark(
    String videoId,
    int timestampSeconds,
    String note,
  ) async {
    _videoBookmarks.add(
      VideoBookmark(
        id: 'vbm_${DateTime.now().microsecondsSinceEpoch}',
        videoId: videoId,
        timestampSeconds: timestampSeconds,
        note: note,
        createdAt: DateTime.now(),
      ),
    );
    await _prefs?.setString(
      _kVideoBookmarks,
      jsonEncode(_videoBookmarks.map((b) => b.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> removeVideoBookmark(String bookmarkId) async {
    _videoBookmarks.removeWhere((b) => b.id == bookmarkId);
    await _prefs?.setString(
      _kVideoBookmarks,
      jsonEncode(_videoBookmarks.map((b) => b.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> recordMcqAttempt(McqQuestion question, int selectedIndex) async {
    _mcqAttempts[question.id] = McqAttempt(
      questionId: question.id,
      selectedIndex: selectedIndex,
      isCorrect: selectedIndex == question.correctIndex,
      attemptedAt: DateTime.now(),
    );
    await _prefs?.setString(
      _kMcqAttempts,
      jsonEncode(_mcqAttempts.map((k, v) => MapEntry(k, v.toJson()))),
    );
    notifyListeners();
  }

  Future<void> toggleMcqBookmark(String questionId) async {
    if (_bookmarkedMcqIds.contains(questionId)) {
      _bookmarkedMcqIds.remove(questionId);
    } else {
      _bookmarkedMcqIds.add(questionId);
    }
    await _prefs?.setStringList(_kBookmarkedMcqs, _bookmarkedMcqIds.toList());
    notifyListeners();
  }

  Future<void> saveMcqNote(String questionId, String note) async {
    _mcqNotes[questionId] = note;
    await _prefs?.setString(_kMcqNotes, jsonEncode(_mcqNotes));
    notifyListeners();
  }

  Future<void> saveTestResult(TestResult result) async {
    _testResults.insert(0, result);
    await _prefs?.setString(
      _kTestResults,
      jsonEncode(_testResults.map((r) => r.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> toggleTreasureBookmark(String id) async {
    if (_bookmarkedTreasureIds.contains(id)) {
      _bookmarkedTreasureIds.remove(id);
    } else {
      _bookmarkedTreasureIds.add(id);
    }
    await _prefs?.setStringList(
        _kBookmarkedTreasures, _bookmarkedTreasureIds.toList());
    notifyListeners();
  }

  Future<void> addCustomTreasure({
    required String subjectId,
    required String title,
    required List<String> points,
    String? mnemonic,
  }) async {
    _customTreasures.insert(
      0,
      TreasureCard(
        id: 'ctr_${DateTime.now().microsecondsSinceEpoch}',
        subjectId: subjectId,
        title: title,
        category: 'My Treasure Note',
        summaryPoints: points,
        mnemonic: mnemonic,
        isCustom: true,
      ),
    );
    await _prefs?.setString(
      _kCustomTreasures,
      jsonEncode(_customTreasures.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> resetStudyProgress() async {
    _mcqAttempts.clear();
    _testResults.clear();
    _completedVideoIds.clear();
    _videoProgressSeconds.clear();
    await _prefs?.remove(_kMcqAttempts);
    await _prefs?.remove(_kTestResults);
    await _prefs?.remove(_kCompletedVideos);
    await _prefs?.remove(_kVideoProgress);
    notifyListeners();
  }

  static String _fileExtension(String filePath) {
    final name = _fileName(filePath);
    final dot = name.lastIndexOf('.');
    if (dot <= 0) return '';
    return name.substring(dot).toLowerCase();
  }

  static String _fileName(String filePath) {
    final segments = filePath.split(RegExp(r'[/\\]')).where((s) => s.isNotEmpty);
    return segments.isEmpty ? filePath : segments.last;
  }

  static String _baseNameWithoutExtension(String filePath) {
    final name = _fileName(filePath);
    final dot = name.lastIndexOf('.');
    return dot <= 0 ? name : name.substring(0, dot);
  }

  static String _parentFolderName(String filePath) {
    final segments =
        filePath.split(RegExp(r'[/\\]')).where((s) => s.isNotEmpty).toList();
    if (segments.length < 2) return 'Imported Lectures';
    return segments[segments.length - 2];
  }
}
