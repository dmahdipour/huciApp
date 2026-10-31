import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/music_provider.dart';
import 'route_observer.dart';

/// Mix into any screen that owns a background track.
/// Plays on enter • pauses when covered • resumes on return.
mixin PageMusic<T extends StatefulWidget> on State<T> implements RouteAware {
  AppMusic get pageMusic;
  MusicProvider get _music => context.read<MusicProvider>();
  bool _restartOnNextReturn = true;

  void preserveMusicPositionOnNextReturn() {
    _restartOnNextReturn = false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _music.playFor(pageMusic);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPushNext() => _music.pause();

  @override
  void didPopNext() {
    final restart = _restartOnNextReturn;
    _restartOnNextReturn = true;
    _music.playFor(pageMusic, restart: restart);
  }

  @override
  void didPop() => _music.stop();

  @override
  void didPush() => _music.playFor(pageMusic);
}
