import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prepladder_fmge/data/fmge_seed_data.dart';
import 'package:prepladder_fmge/models/fmge_models.dart';
import 'package:prepladder_fmge/main.dart';
import 'package:prepladder_fmge/services/app_updater_service.dart';
import 'package:prepladder_fmge/services/video_player_service.dart';
import 'package:prepladder_fmge/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    VideoPlayerRuntime.testMode = true;
    SharedPreferences.setMockInitialValues({});
  });

  test('Contains all 19 FMGE subjects and auto-detects subject from path', () {
    expect(FmgeSeedData.subjects.length, 19);
    expect(
      FmgeSeedData.detectSubjectIdFromPath(
          r'E:\FMGE\Anatomy\01_Brachial_Plexus.mp4'),
      'anatomy',
    );
    expect(
      FmgeSeedData.detectSubjectIdFromPath(
          r'E:\FMGE\Pharmacology_Antidotes.mkv'),
      'pharmacology',
    );
  });

  test('AppState imports videos, saves MCQ attempts, bookmarks, and treasures',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs: prefs);
    await state.initialize();

    final added = await state.importVideoFiles([
      r'E:\FMGE\Pathology\01_Anemia.mp4',
      r'E:\FMGE\Surgery\02_Trauma.mkv',
      r'E:\FMGE\notes.pdf',
    ]);
    expect(added, 2);
    // Catalog videos may also be playable; scope this to the imports.
    final imported =
        state.allLectures.where((v) => v.id.startsWith('imp_')).toList();
    expect(imported.length, 2);
    expect(imported.every((v) => v.hasPlayableSource), isTrue);

    final q = state.allQuestions.first;
    await state.recordMcqAttempt(q, q.correctIndex);
    expect(state.totalAttemptedMcqs, 1);
    expect(state.totalCorrectMcqs, 1);

    await state.toggleMcqBookmark(q.id);
    expect(state.isMcqBookmarked(q.id), isTrue);

    await state.addVideoBookmark('lec_anat_1', 125, 'Key brachial plexus diagram');
    expect(state.bookmarksForVideo('lec_anat_1').length, 1);

    await state.addCustomTreasure(
      subjectId: 'medicine',
      title: 'Hyperkalemia ECG Sequence',
      points: ['Tall peaked T waves', 'Widened QRS'],
    );
    expect(
      state.allTreasures.any((t) => t.title == 'Hyperkalemia ECG Sequence'),
      isTrue,
    );
    expect(
      AppUpdaterService.parseUpdateIfNewer(
        '{"version":"1.0.2","buildNumber":2,"apkUrl":"https://example.com/app.apk"}',
        1,
      )?.version,
      '1.0.2',
    );
    expect(
      AppUpdaterService.parseUpdateIfNewer(
        '{"version":"1.0.0","buildNumber":1,"apkUrl":"https://example.com/app.apk"}',
        1,
      ),
      isNull,
    );
  });

  test('Bundled streamer catalog lands in every subject tab', () async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs: prefs);
    await state.initialize();

    final streamVideos =
        state.allLectures.where((v) => v.id.startsWith('stream_')).toList();
    expect(streamVideos.length, 1233);

    // Every one of the 19 subject tabs must contain its share of videos.
    for (final subject in FmgeSeedData.subjects) {
      final inTab = streamVideos.where((v) => v.subjectId == subject.id);
      expect(inTab.isNotEmpty, isTrue,
          reason: 'No catalog videos under ${subject.id}');
      expect(
        state.lecturesForSubject(subject.id)
            .any((v) => v.id.startsWith('stream_')),
        isTrue,
        reason: 'Catalog videos missing from ${subject.id} tab',
      );
    }

    // Network entries must be playable (non-placeholder, non-empty source).
    expect(
      streamVideos.every(
        (v) => v.hasPlayableSource && v.sourceType == VideoSourceType.network,
      ),
      isTrue,
    );
  });

  testWidgets('PrepLadder FMGE app renders and switches tabs on desktop & mobile',
      (WidgetTester tester) async {
    late AppState state;
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      state = AppState(prefs: prefs);
      await state.initialize();
    });

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(PrepLadderFmgeApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('PrepLadder FMGE'), findsOneWidget);
    expect(find.text('QBank of the Day'), findsOneWidget);

    // Edition picker lives in the app bar title.
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    expect(find.text('PrepLadder X'), findsOneWidget);
    expect(find.text('PrepLadder XI'), findsOneWidget);
    await tester.tap(find.text('PrepLadder X'));
    await tester.pumpAndSettle();
    expect(find.text('QBank X Active Guidance'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PrepLadder XI'));
    await tester.pumpAndSettle();
    expect(find.text('Next-Gen FMGE / NExT XI'), findsOneWidget);

    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.text('All 19 Subjects'), findsOneWidget);

    await tester.tap(find.text('QBank'));
    await tester.pumpAndSettle();
    expect(find.text('Custom QBank Module Builder'), findsOneWidget);

    await tester.tap(find.text('Tests'));
    await tester.pumpAndSettle();
    expect(find.text('FMGE Test Series'), findsOneWidget);

    await tester.tap(find.text('Treasures'));
    await tester.pumpAndSettle();
    expect(find.text('Must-Know Emergency Antidotes'), findsOneWidget);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Overall MCQ Accuracy'), findsOneWidget);

    // Also verify mobile phone layout (400x800) renders without overflow.
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('QBank of the Day'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('QBank of the Day'), findsOneWidget);
  });
}
