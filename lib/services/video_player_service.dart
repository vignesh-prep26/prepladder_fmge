import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class VideoPlayerRuntime {
  static bool initialized = false;
  static bool testMode = false;

  static void ensureInitialized() {
    if (testMode || initialized) return;
    try {
      MediaKit.ensureInitialized();
      initialized = true;
    } catch (_) {
      // Fallback safely if native media_kit binaries are absent (e.g. headless tests).
    }
  }
}

class LecturePlaybackHandle {
  LecturePlaybackHandle._({
    required this.player,
    required this.controller,
  });

  final Player? player;
  final VideoController? controller;

  static LecturePlaybackHandle create() {
    if (VideoPlayerRuntime.testMode || !VideoPlayerRuntime.initialized) {
      return LecturePlaybackHandle._(player: null, controller: null);
    }
    final player = Player();
    final controller = VideoController(player);
    return LecturePlaybackHandle._(player: player, controller: controller);
  }

  Future<void> open(String sourcePath, {bool isAsset = false}) async {
    final p = player;
    if (p == null) return;
    final uri = isAsset ? 'asset:///$sourcePath' : sourcePath;
    await p.open(Media(uri), play: true);
  }

  Future<void> playOrPause() async {
    await player?.playOrPause();
  }

  Future<void> seek(Duration position) async {
    await player?.seek(position);
  }

  Future<void> setRate(double rate) async {
    await player?.setRate(rate);
  }

  Future<void> dispose() async {
    await player?.dispose();
  }
}
