import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../services/folder_scanner_stub.dart'
    if (dart.library.io) '../services/folder_scanner_io.dart';
import '../services/stream_keys.dart';
import '../services/supabase_sync_service.dart';

class AppState extends ChangeNotifier {
  AppState({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  static const _kDarkMode = 'dark_mode';
  static const _kSelectedGoal = 'selected_goal';
  static const _kLibraryKey = 'library_key';
  static const _kPrepxKey = 'prepx_library_key';
  static const _kSelectedEdition = 'selected_edition';
  static const _kExamDate = 'exam_date';
  static const _kDailyGoal = 'daily_goal';
  static const _kStreakDays = 'streak_days';
  static const _kLastVideoId = 'last_video_id';
  static const _kImportedVideos = 'imported_videos';
  static const _kCloudVideos = 'cloud_videos';
  static const _kSyncProfileId = 'sync_profile_id';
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
  static const _kSparkReviews = 'spark_reviews';
  static const _kUpdateManifestUrl = 'update_manifest_url';
  static const _kAccentColor = 'accent_color';
  static const _kCardRadius = 'card_radius';
  static const _kTextScale = 'text_scale';
  static const _kShowPreviewPanel = 'show_preview_panel';

  static const Set<String> supportedVideoExtensions = {
    '.mp4',
    '.mkv',
    '.mov',
    '.webm',
    '.avi',
    '.m4v',
  };

  bool _isDarkMode = false;
  String _selectedGoal = 'FMGE';
  PrepLadderEdition _selectedEdition = PrepLadderEdition.v6;
  DateTime _examDate = DateTime.now().add(const Duration(days: 65));
  int _dailyMcqGoal = 50;
  int _streakDays = 7;
  String? _lastWatchedVideoId;

  final List<VideoLecture> _catalogVideos = [];
  final List<VideoLecture> _importedVideos = [];
  final List<VideoLecture> _cloudVideos = [];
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
  final Map<String, DateTime> _sparkNextReviewAt = {};
  String _libraryKey = '';
  String _prepxKey = '';
  String _updateManifestUrl =
      'https://raw.githubusercontent.com/vignesh-prep26/prepladder_fmge/main/version.json';
  String _syncProfileId = 'fmge_learner_1';
  bool _isSyncing = false;
  String? _lastSyncStatus;
  int _accentColorValue = 0xFF2D81F7;
  double _cardRadius = 16.0;
  double _textScale = 1.0;
  bool _showPreviewPanel = false;

  bool get isDarkMode => _isDarkMode;
  String get selectedGoal => _selectedGoal;
  PrepLadderEdition get selectedEdition => _selectedEdition;
  DateTime get examDate => _examDate;
  int get dailyMcqGoal => _dailyMcqGoal;
  int get streakDays => _streakDays;
  String? get lastWatchedVideoId => _lastWatchedVideoId;
  String get updateManifestUrl => _updateManifestUrl;

  String get libraryKey => _libraryKey;
  bool get hasLibraryKey => _libraryKey.isNotEmpty;
  bool get hasPrepxKey => _prepxKey.isNotEmpty;

  /// True if [v] streams from a server whose key the user has not entered.
  bool missingKeyFor(VideoLecture v) {
    final u = v.sourcePath;
    if (u.startsWith('$kMainStreamerBase/')) return _libraryKey.isEmpty;
    if (u.startsWith('$kPrepXStreamerBase/')) return _prepxKey.isEmpty;
    return false;
  }

  String playableUrl(VideoLecture v) => keyedStreamUrl(v.sourcePath,
      mainKey: _libraryKey, prepxKey: _prepxKey);

  Future<void> setLibraryKey(String key) async {
    _libraryKey = key.trim();
    await _prefs?.setString(_kLibraryKey, _libraryKey);
    notifyListeners();
  }

  Future<void> setPrepxKey(String key) async {
    _prepxKey = key.trim();
    await _prefs?.setString(_kPrepxKey, _prepxKey);
    notifyListeners();
  }
  String get syncProfileId => _syncProfileId;
  bool get isSyncing => _isSyncing;
  String? get lastSyncStatus => _lastSyncStatus;
  int get cloudVideoCount => _cloudVideos.length;
  int get accentColorValue => _accentColorValue;
  double get cardRadius => _cardRadius;
  double get textScale => _textScale;
  bool get showPreviewPanel => _showPreviewPanel;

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

  List<TreasureCard> treasuresForEdition(PrepLadderEdition edition) =>
      allTreasures.where((t) => t.edition == edition).toList();

  List<TreasureCard> get activeEditionTreasures =>
      treasuresForEdition(_selectedEdition);

  List<McqQuestion> questionsForEdition(PrepLadderEdition edition) =>
      allQuestions.where((q) => q.edition == edition).toList();

  List<McqQuestion> get activeEditionQuestions =>
      questionsForEdition(_selectedEdition);

  List<MockTest> testsForEdition(PrepLadderEdition edition) =>
      allTests.where((t) => t.edition == edition).toList();

  List<MockTest> get activeEditionTests => testsForEdition(_selectedEdition);

  List<LiveClassSession> liveSessionsForEdition(PrepLadderEdition edition) =>
      FmgeSeedData.liveClassSessions
          .where((s) => s.edition == edition)
          .toList();

  List<LiveClassSession> get activeEditionLiveSessions =>
      liveSessionsForEdition(_selectedEdition);

  List<IntegratedEssential> get integratedEssentials =>
      FmgeSeedData.integratedEssentials;

  List<VideoLecture> get allLectures {
    return [
      ..._importedVideos,
      ..._cloudVideos,
      ..._catalogVideos,
      ...FmgeSeedData.starterLectures,
    ];
  }

  List<VideoLecture> get playableLectures =>
      allLectures.where((v) => v.hasPlayableSource).toList();

  List<VideoLecture> get activeEditionLectures =>
      lecturesForEdition(_selectedEdition);

  List<VideoLecture> get activePlayableLectures =>
      activeEditionLectures.where((v) => v.hasPlayableSource).toList();

  List<VideoLecture> lecturesForSubject(
    String subjectId, {
    PrepLadderEdition? edition,
  }) {
    return allLectures.where((v) {
      if (v.subjectId != subjectId) return false;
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
    final editionVideos = activeEditionLectures;
    if (_lastWatchedVideoId != null) {
      for (final v in editionVideos) {
        if (v.id == _lastWatchedVideoId) return v;
      }
    }
    final editionPlayable = activePlayableLectures;
    if (editionPlayable.isNotEmpty) return editionPlayable.first;
    if (editionVideos.isNotEmpty) return editionVideos.first;
    return null;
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

  List<McqQuestion> get errorFileQuestions => allQuestions.where((q) {
        final a = _mcqAttempts[q.id];
        return a != null && !a.isCorrect;
      }).toList();

  bool isSparkDue(String treasureId) {
    final dueAt = _sparkNextReviewAt[treasureId];
    if (dueAt == null) return true;
    return !dueAt.isAfter(DateTime.now());
  }

  DateTime? sparkNextReviewFor(String treasureId) =>
      _sparkNextReviewAt[treasureId];

  int get sparkDueCount =>
      activeEditionTreasures.where((t) => isSparkDue(t.id)).length;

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

  List<McqQuestion> get ibqQuestions =>
      allQuestions.where((q) => q.imageAssetPath != null).toList();

  Map<McqErrorTag, int> get errorTagCounts {
    final counts = {for (final t in McqErrorTag.values) t: 0};
    for (final a in _mcqAttempts.values) {
      if (!a.isCorrect && a.errorTag != null) {
        counts[a.errorTag!] = (counts[a.errorTag!] ?? 0) + 1;
      }
    }
    return counts;
  }

  int phaseAttemptedCount(SubjectPhase phase) {
    final subjectIds =
        subjects.where((s) => s.phase == phase).map((s) => s.id).toSet();
    return allQuestions
        .where((q) =>
            subjectIds.contains(q.subjectId) &&
            _mcqAttempts.containsKey(q.id))
        .length;
  }

  double phaseAccuracyPercent(SubjectPhase phase) {
    final subjectIds =
        subjects.where((s) => s.phase == phase).map((s) => s.id).toSet();
    var attempted = 0;
    var correct = 0;
    for (final q in allQuestions) {
      if (!subjectIds.contains(q.subjectId)) continue;
      final a = _mcqAttempts[q.id];
      if (a != null) {
        attempted++;
        if (a.isCorrect) correct++;
      }
    }
    if (attempted == 0) return 0;
    return (correct / attempted) * 100;
  }

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    _loadFromPrefs();
    await _loadBundledVideoCatalog();
    notifyListeners();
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

    _libraryKey = prefs.getString(_kLibraryKey) ?? '';
    _prepxKey = prefs.getString(_kPrepxKey) ?? '';
    _updateManifestUrl =
        prefs.getString(_kUpdateManifestUrl) ?? _updateManifestUrl;
    _syncProfileId = prefs.getString(_kSyncProfileId) ?? 'fmge_learner_1';
    _accentColorValue = prefs.getInt(_kAccentColor) ?? 0xFF2D81F7;
    _selectedGoal = prefs.getString(_kSelectedGoal) ?? 'FMGE';
    _cardRadius = prefs.getDouble(_kCardRadius) ?? 16.0;
    _textScale = prefs.getDouble(_kTextScale) ?? 1.0;
    _showPreviewPanel = prefs.getBool(_kShowPreviewPanel) ?? false;

    final cloudRaw = prefs.getString(_kCloudVideos);
    if (cloudRaw != null) {
      final decoded = jsonDecode(cloudRaw) as List<dynamic>;
      _cloudVideos
        ..clear()
        ..addAll(decoded
            .map((e) => VideoLecture.fromJson(e as Map<String, dynamic>)));
    }

    final customTrRaw = prefs.getString(_kCustomTreasures);
    if (customTrRaw != null) {
      final decoded = jsonDecode(customTrRaw) as List<dynamic>;
      _customTreasures
        ..clear()
        ..addAll(decoded.map(
            (e) => TreasureCard.fromJson(e as Map<String, dynamic>)));
    }

    final sparkRaw = prefs.getString(_kSparkReviews);
    if (sparkRaw != null) {
      final decoded = jsonDecode(sparkRaw) as Map<String, dynamic>;
      _sparkNextReviewAt
        ..clear()
        ..addAll(decoded.map((k, v) =>
            MapEntry(k, DateTime.tryParse(v.toString()) ?? DateTime.now())));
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
        ..addAll(rawList.map(
            (e) => VideoLecture.fromJson(e as Map<String, dynamic>)));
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

  Future<void> setGoal(String goal) async {
    if (_selectedGoal == goal) return;
    _selectedGoal = goal;
    await _prefs?.setString(_kSelectedGoal, goal);
    notifyListeners();
  }

  Future<void> setUpdateManifestUrl(String url) async {
    _updateManifestUrl = url.trim();
    await _prefs?.setString(_kUpdateManifestUrl, _updateManifestUrl);
    notifyListeners();
  }

  Future<void> togglePreviewPanel() async {
    _showPreviewPanel = !_showPreviewPanel;
    await _prefs?.setBool(_kShowPreviewPanel, _showPreviewPanel);
    notifyListeners();
  }

  Future<void> setAppearance({
    int? accentColorValue,
    double? cardRadius,
    double? textScale,
  }) async {
    if (accentColorValue != null) {
      _accentColorValue = accentColorValue;
      await _prefs?.setInt(_kAccentColor, accentColorValue);
    }
    if (cardRadius != null) {
      _cardRadius = cardRadius;
      await _prefs?.setDouble(_kCardRadius, cardRadius);
    }
    if (textScale != null) {
      _textScale = textScale;
      await _prefs?.setDouble(_kTextScale, textScale);
    }
    notifyListeners();
  }

  Future<void> resetAppearance() async {
    _accentColorValue = 0xFF2563EB;
    _cardRadius = 16.0;
    _textScale = 1.0;
    _isDarkMode = false;
    await _prefs?.remove(_kAccentColor);
    await _prefs?.remove(_kCardRadius);
    await _prefs?.remove(_kTextScale);
    await _prefs?.setBool(_kDarkMode, false);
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
    final prevTag = _mcqAttempts[question.id]?.errorTag;
    _mcqAttempts[question.id] = McqAttempt(
      questionId: question.id,
      selectedIndex: selectedIndex,
      isCorrect: selectedIndex == question.correctIndex,
      attemptedAt: DateTime.now(),
      errorTag: selectedIndex == question.correctIndex ? null : prevTag,
    );
    await _prefs?.setString(
      _kMcqAttempts,
      jsonEncode(_mcqAttempts.map((k, v) => MapEntry(k, v.toJson()))),
    );
    notifyListeners();
  }

  Future<void> tagMcqError(String questionId, McqErrorTag tag) async {
    final existing = _mcqAttempts[questionId];
    if (existing == null) return;
    _mcqAttempts[questionId] = McqAttempt(
      questionId: existing.questionId,
      selectedIndex: existing.selectedIndex,
      isCorrect: existing.isCorrect,
      attemptedAt: existing.attemptedAt,
      errorTag: tag,
    );
    await _prefs?.setString(
      _kMcqAttempts,
      jsonEncode(_mcqAttempts.map((k, v) => MapEntry(k, v.toJson()))),
    );
    notifyListeners();
  }

  Future<void> recordSparkReview(String treasureId, int intervalDays) async {
    _sparkNextReviewAt[treasureId] =
        DateTime.now().add(Duration(days: intervalDays));
    await _prefs?.setString(
      _kSparkReviews,
      jsonEncode(_sparkNextReviewAt
          .map((k, v) => MapEntry(k, v.toIso8601String()))),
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
    PrepLadderEdition? edition,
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
        edition: edition ?? _selectedEdition,
        isCustom: true,
      ),
    );
    await _prefs?.setString(
      _kCustomTreasures,
      jsonEncode(_customTreasures.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> setSyncProfileId(String profileId) async {
    final trimmed = profileId.trim();
    if (trimmed.isEmpty) return;
    _syncProfileId = trimmed;
    await _prefs?.setString(_kSyncProfileId, _syncProfileId);
    notifyListeners();
  }

  Future<String> addCloudVideoUrl({
    required String subjectId,
    required PrepLadderEdition edition,
    required String title,
    required String url,
    String chapter = 'Cloud Lectures',
    bool publishToSupabase = true,
    SupabaseSyncService? service,
  }) async {
    final cleanUrl = url.trim();
    final subject = FmgeSeedData.subjectById(subjectId);
    final lecture = VideoLecture(
      id: 'supa_${DateTime.now().microsecondsSinceEpoch}',
      subjectId: subjectId,
      chapter: chapter.trim().isEmpty ? 'Cloud Lectures' : chapter.trim(),
      title: title.trim().isEmpty ? 'Cloud Video Lecture' : title.trim(),
      faculty: subject.faculty,
      durationMinutes: 40,
      sourceType: VideoSourceType.network,
      sourcePath: cleanUrl,
      edition: edition,
      isHighYield: true,
      tags: ['Supabase', edition.shortLabel],
      orderIndex: _cloudVideos.length,
    );
    _cloudVideos.insert(0, lecture);
    await _prefs?.setString(
      _kCloudVideos,
      jsonEncode(_cloudVideos.map((v) => v.toJson()).toList()),
    );
    var status = 'Added "${lecture.title}" to ${edition.title}.';
    if (publishToSupabase) {
      try {
        await (service ?? SupabaseSyncService()).publishVideoRecord(lecture);
        status = 'Saved & published to Supabase (${edition.title}).';
      } catch (e) {
        status = 'Saved locally in ${edition.title}; Supabase note: $e';
      }
    }
    _lastSyncStatus = status;
    notifyListeners();
    return status;
  }

  Future<String> pushToSupabase({SupabaseSyncService? service}) async {
    _isSyncing = true;
    notifyListeners();
    try {
      final client = service ?? SupabaseSyncService();
      await client.pushStudySync(
        profileId: _syncProfileId,
        payload: {
          'selected_goal': _selectedGoal,
          'selected_edition': _selectedEdition.id,
          'mcq_attempts': _mcqAttempts.map((k, v) => MapEntry(k, v.toJson())),
          'completed_videos': _completedVideoIds.toList(),
          'video_progress': _videoProgressSeconds,
          'spark_reviews':
              _sparkNextReviewAt.map((k, v) => MapEntry(k, v.toIso8601String())),
        },
      );
      for (final lec in _cloudVideos) {
        await client.publishVideoRecord(lec);
      }
      _lastSyncStatus =
          'Synced progress & ${_cloudVideos.length} cloud videos to Supabase.';
    } catch (e) {
      _lastSyncStatus = 'Push failed: $e';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
    return _lastSyncStatus!;
  }

  Future<String> syncFromSupabase({SupabaseSyncService? service}) async {
    _isSyncing = true;
    notifyListeners();
    try {
      final client = service ?? SupabaseSyncService();
      final remoteVideos = await client.fetchCloudVideos();
      final byId = {for (final v in _cloudVideos) v.id: v};
      for (final rv in remoteVideos) {
        byId[rv.id] = rv;
      }
      _cloudVideos
        ..clear()
        ..addAll(byId.values);
      await _prefs?.setString(
        _kCloudVideos,
        jsonEncode(_cloudVideos.map((v) => v.toJson()).toList()),
      );

      final syncRow = await client.pullStudySync(_syncProfileId);
      if (syncRow != null) {
        final rawAttempts =
            (syncRow['mcq_attempts'] as Map<String, dynamic>?) ?? {};
        for (final entry in rawAttempts.entries) {
          _mcqAttempts.putIfAbsent(
            entry.key,
            () => McqAttempt.fromJson(entry.value as Map<String, dynamic>),
          );
        }
        final completed =
            (syncRow['completed_videos'] as List<dynamic>?)?.cast<String>() ??
                const [];
        _completedVideoIds.addAll(completed);
      }
      _lastSyncStatus =
          'Pulled ${remoteVideos.length} Supabase videos & study state.';
    } catch (e) {
      _lastSyncStatus = 'Pull failed: $e';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
    return _lastSyncStatus!;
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
