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
  Future<void> _pendingOperation = Future<void>.value();
  AppMusic? _current;
  bool _muted = false;

  AppMusic? get current => _current;
  bool get muted => _muted;

  Future<void> playFor(AppMusic music, {bool restart = false}) {
    return _serialize('play', () async {
      if (_muted) {
        _current = music;
        notifyListeners();
        return;
      }
      await _ensurePlaying(music, restart: restart);
    });
  }

  Future<void> _ensurePlaying(AppMusic music, {bool restart = false}) async {
    if (_current == music && !restart) {
      if (_player.state == PlayerState.paused ||
          _player.state == PlayerState.playing) {
        try {
          // Resume even when reported as playing; platform state can be stale.
          await _player.resume();
          return;
        } catch (error) {
          debugPrint('🎵 Music resume error, restarting track: $error');
        }
      }
    }

    _current = music;
    notifyListeners();
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.35);
    await _player.play(AssetSource(music.asset));
  }

  Future<void> pause() {
    return _serialize('pause', () async {
      if (_player.state == PlayerState.playing) await _player.pause();
    });
  }

  Future<void> stop() {
    return _serialize('stop', () async {
      _current = null;
      notifyListeners();
      await _player.stop();
    });
  }

  Future<void> setMuted(bool muted) {
    return _serialize('mute', () async {
      _muted = muted;
      if (muted) {
        if (_player.state == PlayerState.playing) await _player.pause();
      } else if (_current != null) {
        await _ensurePlaying(_current!);
      }
      notifyListeners();
    });
  }

  Future<void> _serialize(String operation, Future<void> Function() action) {
    final result = _pendingOperation.then((_) => action());
    _pendingOperation = result.catchError((Object error, StackTrace stack) {
      debugPrint('🎵 Music $operation error: $error');
    });
    return _pendingOperation;
  }

  // Silence when app goes to background, resume when it comes back
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      pause();
    } else if (state == AppLifecycleState.resumed &&
        _current != null &&
        !_muted) {
      final music = _current!;
      _serialize(
        'resume after app lifecycle change',
        () => _ensurePlaying(music),
      );
    }
  }

  @override
  void dispose() {
    _player.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
