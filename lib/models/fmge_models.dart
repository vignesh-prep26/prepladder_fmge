import 'package:flutter/material.dart';

enum PrepLadderEdition {
  v6(
    id: 'v6',
    title: 'PrepLadder 6.0',
    shortLabel: '6.0',
    tagline: 'Foundation Video Lectures, QBank 6.0 & Rapid Revision Notes',
    badge: 'Foundation Core',
    accentColorValue: 0xFF2563EB,
  ),
  vX(
    id: 'vX',
    title: 'PrepLadder X',
    shortLabel: 'X',
    tagline: 'Clinical Vignettes, Active Guidance & High-Yield Pearls',
    badge: 'Clinical Pro',
    accentColorValue: 0xFF7C3AED,
  ),
  vXI(
    id: 'vXI',
    title: 'PrepLadder XI',
    shortLabel: 'XI',
    tagline: 'Next-Gen FMGE / NExT Adaptive Prep, PYQ Recalls & Flashcards',
    badge: 'Next-Gen 2026',
    accentColorValue: 0xFF059669,
  );

  const PrepLadderEdition({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.tagline,
    required this.badge,
    required this.accentColorValue,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String tagline;
  final String badge;
  final int accentColorValue;

  Color get accentColor => Color(accentColorValue);

  static PrepLadderEdition fromId(String? id) {
    return PrepLadderEdition.values.firstWhere(
      (e) => e.id == id,
      orElse: () => PrepLadderEdition.v6,
    );
  }
}

enum SubjectPhase {
  preClinical('Pre-Clinical'),
  paraClinical('Para-Clinical'),
  clinical('Clinical');

  const SubjectPhase(this.label);
  final String label;
}

enum VideoSourceType {
  localFile,
  asset,
  network,
  placeholder,
}

enum McqDifficulty {
  easy('Easy'),
  moderate('Moderate'),
  hard('High-Yield Hard');

  const McqDifficulty(this.label);
  final String label;
}

enum McqErrorTag {
  conceptualGap('Conceptual Gap'),
  sillyMistake('Silly Mistake'),
  misreadStem('Misread Stem'),
  memoryLapse('Memory Lapse'),
  guesswork('Guesswork');

  const McqErrorTag(this.label);
  final String label;

  static McqErrorTag? fromName(String? name) {
    if (name == null) return null;
    for (final tag in McqErrorTag.values) {
      if (tag.name == name) return tag;
    }
    return null;
  }
}

enum ProfGroup {
  prof1('Prof 1'),
  prof2('Prof 2'),
  finalPart1('Final Prof Part: 1'),
  finalPart2Major('Final Prof Part: 2 (Major)'),
  finalPart2Minor('Final Prof Part: 2 (Minor)');

  const ProfGroup(this.label);
  final String label;
}

enum TestCategory {
  grand('Grand Tests'),
  rrr('RRR'),
  te('T&E'),
  mini('Mini Tests'),
  subject('Subject Test'),
  pyq('Past Exams');

  const TestCategory(this.label);
  final String label;
}

class FmgeSubject {
  const FmgeSubject({
    required this.id,
    required this.name,
    required this.shortName,
    required this.faculty,
    required this.phase,
    required this.weightageMarks,
    required this.colorValue,
    required this.icon,
    required this.keywords,
    this.profGroup = ProfGroup.finalPart2Major,
    this.studyDays = 10,
    this.qbankTotalCount = 60,
    this.facultyBio = '',
  });

  final String id;
  final String name;
  final String shortName;
  final String faculty;
  final SubjectPhase phase;
  final int weightageMarks;
  final int colorValue;
  final IconData icon;
  final List<String> keywords;
  final ProfGroup profGroup;
  final int studyDays;
  final int qbankTotalCount;
  final String facultyBio;

  Color get color => Color(colorValue);
}

class LiveClassSession {
  const LiveClassSession({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.faculty,
    required this.batchName,
    required this.dateLabel,
    required this.timeLabel,
    required this.dayNumber,
    this.edition = PrepLadderEdition.vXI,
    this.isLiveNow = false,
    this.durationMinutes = 60,
  });

  final String id;
  final String subjectId;
  final String title;
  final String faculty;
  final String batchName;
  final String dateLabel;
  final String timeLabel;
  final int dayNumber;
  final PrepLadderEdition edition;
  final bool isLiveNow;
  final int durationMinutes;
}

class VideoLecture {
  const VideoLecture({
    required this.id,
    required this.subjectId,
    required this.chapter,
    required this.title,
    required this.faculty,
    required this.durationMinutes,
    required this.sourceType,
    required this.sourcePath,
    this.edition = PrepLadderEdition.v6,
    this.isHighYield = false,
    this.tags = const [],
    this.orderIndex = 0,
  });

  final String id;
  final String subjectId;
  final String chapter;
  final String title;
  final String faculty;
  final int durationMinutes;
  final VideoSourceType sourceType;
  final String sourcePath;
  final PrepLadderEdition edition;
  final bool isHighYield;
  final List<String> tags;
  final int orderIndex;

  bool get hasPlayableSource =>
      sourceType != VideoSourceType.placeholder && sourcePath.trim().isNotEmpty;

  VideoLecture copyWith({
    String? id,
    String? subjectId,
    String? chapter,
    String? title,
    String? faculty,
    int? durationMinutes,
    VideoSourceType? sourceType,
    String? sourcePath,
    PrepLadderEdition? edition,
    bool? isHighYield,
    List<String>? tags,
    int? orderIndex,
  }) {
    return VideoLecture(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      chapter: chapter ?? this.chapter,
      title: title ?? this.title,
      faculty: faculty ?? this.faculty,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      sourceType: sourceType ?? this.sourceType,
      sourcePath: sourcePath ?? this.sourcePath,
      edition: edition ?? this.edition,
      isHighYield: isHighYield ?? this.isHighYield,
      tags: tags ?? this.tags,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'chapter': chapter,
        'title': title,
        'faculty': faculty,
        'durationMinutes': durationMinutes,
        'sourceType': sourceType.name,
        'sourcePath': sourcePath,
        'edition': edition.id,
        'isHighYield': isHighYield,
        'tags': tags,
        'orderIndex': orderIndex,
      };

  factory VideoLecture.fromJson(Map<String, dynamic> json) {
    final sourceStr = (json['sourceType'] as String?) ?? 'localFile';
    final sourceType = VideoSourceType.values.firstWhere(
      (e) => e.name == sourceStr,
      orElse: () => VideoSourceType.localFile,
    );
    return VideoLecture(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String? ?? 'anatomy',
      chapter: json['chapter'] as String? ?? 'Imported Lectures',
      title: json['title'] as String? ?? 'Untitled Lecture',
      faculty: json['faculty'] as String? ?? 'FMGE Faculty',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 35,
      sourceType: sourceType,
      sourcePath: json['sourcePath'] as String? ?? '',
      edition: PrepLadderEdition.fromId(json['edition'] as String?),
      isHighYield: json['isHighYield'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
    );
  }
}

class VideoBookmark {
  const VideoBookmark({
    required this.id,
    required this.videoId,
    required this.timestampSeconds,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String videoId;
  final int timestampSeconds;
  final String note;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoId': videoId,
        'timestampSeconds': timestampSeconds,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VideoBookmark.fromJson(Map<String, dynamic> json) {
    return VideoBookmark(
      id: json['id'] as String,
      videoId: json['videoId'] as String,
      timestampSeconds: (json['timestampSeconds'] as num).toInt(),
      note: json['note'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class McqQuestion {
  const McqQuestion({
    required this.id,
    required this.subjectId,
    required this.topic,
    required this.stem,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.pearl,
    this.edition = PrepLadderEdition.v6,
    this.difficulty = McqDifficulty.moderate,
    this.isPyq = false,
    this.pyqTag,
    this.peerCorrectPercent = 68,
    this.imageAssetPath,
    this.learningObjective,
  });

  final String id;
  final String subjectId;
  final String topic;
  final String stem;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String pearl;
  final PrepLadderEdition edition;
  final McqDifficulty difficulty;
  final bool isPyq;
  final String? pyqTag;
  final int peerCorrectPercent;
  final String? imageAssetPath;
  final String? learningObjective;
}

class McqAttempt {
  const McqAttempt({
    required this.questionId,
    required this.selectedIndex,
    required this.isCorrect,
    required this.attemptedAt,
    this.errorTag,
  });

  final String questionId;
  final int selectedIndex;
  final bool isCorrect;
  final DateTime attemptedAt;
  final McqErrorTag? errorTag;

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'selectedIndex': selectedIndex,
        'isCorrect': isCorrect,
        'attemptedAt': attemptedAt.toIso8601String(),
        if (errorTag != null) 'errorTag': errorTag!.name,
      };

  factory McqAttempt.fromJson(Map<String, dynamic> json) {
    return McqAttempt(
      questionId: json['questionId'] as String,
      selectedIndex: (json['selectedIndex'] as num).toInt(),
      isCorrect: json['isCorrect'] as bool,
      attemptedAt: DateTime.tryParse(json['attemptedAt'] as String? ?? '') ??
          DateTime.now(),
      errorTag: McqErrorTag.fromName(json['errorTag'] as String?),
    );
  }
}

class MockTest {
  const MockTest({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.durationMinutes,
    required this.questionIds,
    this.subjectId,
    this.edition = PrepLadderEdition.v6,
  });

  final String id;
  final String title;
  final String subtitle;
  final TestCategory category;
  final int durationMinutes;
  final List<String> questionIds;
  final String? subjectId;
  final PrepLadderEdition edition;
}

class TestResult {
  const TestResult({
    required this.id,
    required this.testId,
    required this.testTitle,
    required this.correctCount,
    required this.wrongCount,
    required this.skippedCount,
    required this.totalQuestions,
    required this.timeSpentSeconds,
    required this.completedAt,
    required this.answers,
  });

  final String id;
  final String testId;
  final String testTitle;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;
  final int totalQuestions;
  final int timeSpentSeconds;
  final DateTime completedAt;
  final Map<String, int> answers;

  double get accuracyPercent =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'testId': testId,
        'testTitle': testTitle,
        'correctCount': correctCount,
        'wrongCount': wrongCount,
        'skippedCount': skippedCount,
        'totalQuestions': totalQuestions,
        'timeSpentSeconds': timeSpentSeconds,
        'completedAt': completedAt.toIso8601String(),
        'answers': answers,
      };

  factory TestResult.fromJson(Map<String, dynamic> json) {
    final rawAnswers = (json['answers'] as Map<String, dynamic>?) ?? {};
    return TestResult(
      id: json['id'] as String,
      testId: json['testId'] as String,
      testTitle: json['testTitle'] as String,
      correctCount: (json['correctCount'] as num).toInt(),
      wrongCount: (json['wrongCount'] as num).toInt(),
      skippedCount: (json['skippedCount'] as num).toInt(),
      totalQuestions: (json['totalQuestions'] as num).toInt(),
      timeSpentSeconds: (json['timeSpentSeconds'] as num).toInt(),
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      answers: rawAnswers.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}

class TreasureCard {
  const TreasureCard({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.category,
    required this.summaryPoints,
    this.mnemonic,
    this.tableRows = const [],
    this.imageAssetPath,
    this.edition = PrepLadderEdition.v6,
    this.isCustom = false,
  });

  final String id;
  final String subjectId;
  final String title;
  final String category;
  final List<String> summaryPoints;
  final String? mnemonic;
  final List<List<String>> tableRows;
  final String? imageAssetPath;
  final PrepLadderEdition edition;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'category': category,
        'summaryPoints': summaryPoints,
        'mnemonic': mnemonic,
        'tableRows': tableRows,
        if (imageAssetPath != null) 'imageAssetPath': imageAssetPath,
        'edition': edition.id,
        'isCustom': isCustom,
      };

  factory TreasureCard.fromJson(Map<String, dynamic> json) {
    final rawRows = (json['tableRows'] as List<dynamic>?) ?? const [];
    return TreasureCard(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      title: json['title'] as String,
      category: json['category'] as String? ?? 'High-Yield Note',
      summaryPoints:
          (json['summaryPoints'] as List<dynamic>?)?.cast<String>() ?? const [],
      mnemonic: json['mnemonic'] as String?,
      tableRows: rawRows
          .map((row) => (row as List<dynamic>).cast<String>())
          .toList(),
      imageAssetPath: json['imageAssetPath'] as String?,
      edition: PrepLadderEdition.fromId(json['edition'] as String?),
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

class IntegratedEssential {
  const IntegratedEssential({
    required this.id,
    required this.title,
    required this.systemName,
    required this.subjectIds,
    required this.clinicalCorrelation,
    required this.keyPoints,
    this.imageAssetPath,
  });

  final String id;
  final String title;
  final String systemName;
  final List<String> subjectIds;
  final String clinicalCorrelation;
  final List<String> keyPoints;
  final String? imageAssetPath;
}
