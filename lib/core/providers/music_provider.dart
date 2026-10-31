import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

enum AppMusic {
  main('music/main.mp3'),
  chanceFlip('music/chanceflip.mp3'),
  play('music/play.mp3'),
  video('music/video.mp3');

  const AppMusic(this.asset);
  final String asset;
}

class MusicProvider extends ChangeNotifier with WidgetsBindingObserver {
  MusicProvider() {
    WidgetsBinding.instance.addObserver(this);
  }
  final AudioPlayer _player = AudioPlayer();
  AppMusic? _current;
  bool _muted = false;

  AppMusic? get current => _current;
  bool get muted => _muted;

  Future<void> playFor(AppMusic music, {bool restart = false}) async {
    if (_muted) {
      _current = music;
      return;
    }
    if (_current == music && !restart) {
      if (_player.state == PlayerState.paused) await _player.resume();
      return;
    }
    _current = music;
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.35);
      await _player.play(AssetSource(music.asset));
    } catch (e) {
      debugPrint('🎵 Music error: $e');
    }
    notifyListeners();
  }

  Future<void> pause() async => _player.pause();

  Future<void> stop() async {
    _current = null;
    await _player.stop();
    notifyListeners();
  }

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    if (muted) {
      await _player.pause();
    } else if (_current != null) {
      await playFor(_current!);
    }
    notifyListeners();
  }

  // Silence when app goes to background, resume when it comes back
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _player.pause();
    } else if (state == AppLifecycleState.resumed &&
        _current != null &&
        !_muted) {
      _player.resume();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
