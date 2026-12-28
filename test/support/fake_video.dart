import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Stands in for Android's player: a 10 second, 480 x 300 video that starts
/// and stops, but shows only a colour.
class FakeVideoPlatform extends VideoPlayerPlatform {
  /// Makes every video impossible to play.
  bool broken = false;
  final calls = <String>[];
  final _events = <int, StreamController<VideoEvent>>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _events.length;
    calls.add('create');
    _events[id] = StreamController<VideoEvent>();
    if (broken) {
      _events[id]!.addError(
        PlatformException(code: 'VideoError', message: 'no decoder'),
      );
    } else {
      _events[id]!.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 10),
          size: const Size(480, 300),
        ),
      );
    }
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  void _playing(int id, bool playing) => _events[id]!.add(
    VideoEvent(
      eventType: VideoEventType.isPlayingStateUpdate,
      isPlaying: playing,
    ),
  );

  @override
  Future<void> play(int playerId) async {
    calls.add('play');
    _playing(playerId, true);
  }

  @override
  Future<void> pause(int playerId) async {
    calls.add('pause');
    _playing(playerId, false);
  }

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
    await _events[playerId]!.close();
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool preventsDisplaySleepDuringVideoPlayback,
  ) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async =>
      calls.add('seek ${position.inSeconds}');

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const ColoredBox(color: Colors.blueGrey);
}
