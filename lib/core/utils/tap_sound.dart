import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class TapSound {
  TapSound._();

  static Future<AudioPool>? _pool;
  static bool _tapRequested = false;

  static Future<AudioPool> _getPool() {
    return _pool ??= AudioPool.create(
      source: AssetSource('music/tap.mp3'),
      minPlayers: 1,
      maxPlayers: 3,
      audioContext: AudioContext(
        android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ),
    );
  }

  static Future<void> initialize() async {
    try {
      await _getPool();
    } catch (error) {
      _pool = null;
      debugPrint('Tap sound initialization error: $error');
    }
  }

  static Future<void> play() async {
    try {
      await (await _getPool()).start(volume: 0.7);
    } catch (error) {
      _pool = null;
      debugPrint('Tap sound playback error: $error');
    }
  }

  static VoidCallback withRequiredSound(VoidCallback action) {
    return () {
      _playForTap();
      action();
    };
  }

  static VoidCallback? withSound(VoidCallback? action) {
    if (action == null) return null;
    return withRequiredSound(action);
  }

  static void _playForTap() {
    if (!_tapRequested) {
      _tapRequested = true;
      scheduleMicrotask(() => _tapRequested = false);
      unawaited(play());
    }
  }
}
