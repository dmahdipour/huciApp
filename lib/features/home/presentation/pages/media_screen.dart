import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/providers/music_provider.dart';
import 'package:telegram_bot/core/utils/page_music.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/media_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/utils/tap_sound.dart';

// ═══════════════════════════════════════════════════════════════════════════
// Palette
// ═══════════════════════════════════════════════════════════════════════════

abstract final class _C {
  static const bg = Color(0xFF020617);
  static const surface = Color(0xFF0F172A);
  static const surfaceHi = Color(0xFF1E293B);
  static const border = Color(0x1AFFFFFF); // ~10% white
  static const textMuted = Color(0xFF94A3B8);
  static const textFaint = Color(0xFF64748B);
  static const accent = Color(0xFF00CED1);
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF10B981);
  static const gold = Color(0xFFF5B83D);
}

// ═══════════════════════════════════════════════════════════════════════════
// Screen
// ═══════════════════════════════════════════════════════════════════════════

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen>
    with WidgetsBindingObserver, PageMusic {
  static const _watchedKey = 'media_watched_at';
  static const int _unlockSeconds = 5;
  static const _listPadding = EdgeInsets.fromLTRB(16, 4, 16, 32);

  bool _isLoading = true;
  String? _errorMessage;
  List<MediaModel> _media = [];
  Map<int, int> _watchedAt = {};
  final Set<int> _opening = {};
  final Set<int> _liking = {};
  Timer? _ticker;

  // Points earned while the user is away in YouTube — shown on return,
  // otherwise the popup would play (and auto-close) in the background.
  int _pendingScore = 0;
  int _pendingTotal = 0;

  AppLocalizations get _loc => AppLocalizations(
    Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
  );

  // ───────────────────────────────────────────────────────────── lifecycle
  @override
  AppMusic get pageMusic => AppMusic.video;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Short delay so the screen is visible again before the popup lands
      Future.delayed(const Duration(milliseconds: 350), _flushScore);
    }
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_watchedKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _watchedAt = map.map(
          (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
        );
      } catch (_) {}
    }
    if (!mounted) return;
    _startTickerIfNeeded();
    await _loadMedia();
  }

  Future<void> _loadMedia() async {
    // Only show the skeleton on first load; pull-to-refresh keeps the list.
    if (_media.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final response = await ApiService.instance.getMedia();
    if (!mounted) return;

    if (response.success && response.data is List) {
      setState(() {
        _media =
            (response.data as List)
                .map((e) => MediaModel.fromJson(e as Map<String, dynamic>))
                .toList();
        _errorMessage = null;
        _isLoading = false;
      });
    } else if (_media.isEmpty) {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    } else {
      _toast(_loc.failedToLoadMedia, error: true);
    }
  }

  // ─────────────────────────────────────────────────────────── watch logic

  bool _isUnlocked(int watchedAtMs) =>
      DateTime.now().millisecondsSinceEpoch >=
      watchedAtMs + _unlockSeconds * 1000;

  int _secondsLeft(int watchedAtMs) {
    final ms =
        watchedAtMs +
        _unlockSeconds * 1000 -
        DateTime.now().millisecondsSinceEpoch;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  int? get _activeVideoId {
    for (final entry in _watchedAt.entries) {
      if (!_isUnlocked(entry.value)) return entry.key;
    }
    return null;
  }

  void _startTickerIfNeeded() {
    if (_ticker?.isActive == true) return;
    if (!_watchedAt.values.any((v) => !_isUnlocked(v))) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _ticker?.cancel();
        return;
      }
      setState(() {});
      if (!_watchedAt.values.any((v) => !_isUnlocked(v))) _ticker?.cancel();
    });
  }

  Future<void> _openVideo(MediaModel media) async {
    final activeId = _activeVideoId;
    if (activeId != null && activeId != media.id) {
      _toast(_loc.finishCurrentVideo);
      return;
    }
    if (!_opening.add(media.id)) return; // double-tap guard

    try {
      HapticFeedback.selectionClick();

      // Only count it as watched if the video actually opened
      var launched = false;
      try {
        launched = await launchUrl(
          Uri.parse(media.url),
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {}

      if (!mounted) return;
      if (!launched) {
        _toast(_loc.reportError, error: true);
        return;
      }
      if (_watchedAt.containsKey(media.id)) return;

      // Start the countdown now, not after the network round-trip.
      setState(() {
        _watchedAt[media.id] = DateTime.now().millisecondsSinceEpoch;
      });
      await _persistWatched();
      _startTickerIfNeeded();

      final response = await ApiService.instance.watchMedia(mediaId: media.id);
      if (!mounted || !response.success) return;

      final addedScore = _parseScore(response.data);
      if (addedScore <= 0) return;

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final newTotal = userProvider.score + addedScore;
      await userProvider.updateScore(newTotal);
      if (mounted) _queueScore(addedScore, newTotal);
    } finally {
      _opening.remove(media.id);
    }
  }

  static int _parseScore(Object? data) {
    final raw = data is Map ? data['addedScore'] : null;
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw) ?? 0;
    return 0;
  }

  Future<void> _persistWatched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _watchedKey,
      jsonEncode(_watchedAt.map((k, v) => MapEntry(k.toString(), v))),
    );
  }

  // ────────────────────────────────────────────────────────────────── likes

  void _onLikeTap(MediaModel media) {
    final at = _watchedAt[media.id];
    if (at == null) {
      _toast(_loc.watchToLike);
      return;
    }
    if (!_isUnlocked(at)) {
      _toast(_loc.likeUnlocksIn);
      return;
    }
    HapticFeedback.lightImpact();
    _toggleLike(media);
  }

  /// Optimistic: updates instantly, rolls back if the server rejects it.
  Future<void> _toggleLike(MediaModel media) async {
    if (!_liking.add(media.id)) return;
    final original = media;
    _replaceMedia(media.id, _withLike(media, !media.liked));

    final response = await ApiService.instance.likeMedia(mediaId: media.id);
    _liking.remove(media.id);
    if (!mounted) return;

    if (!response.success) {
      _replaceMedia(media.id, original);
      _toast(_loc.reportError, error: true);
    }
  }

  void _replaceMedia(int id, MediaModel updated) {
    setState(() {
      final i = _media.indexWhere((m) => m.id == id);
      if (i != -1) _media[i] = updated;
    });
  }

  static MediaModel _withLike(MediaModel m, bool liked) => MediaModel(
    id: m.id,
    name: m.name,
    thumbnail: m.thumbnail,
    description: m.description,
    url: m.url,
    likesCount: m.likesCount + (liked ? 1 : -1),
    liked: liked,
  );

  // ───────────────────────────────────────────────────────────── feedback

  void _queueScore(int added, int total) {
    _pendingScore += added;
    _pendingTotal = total;
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _flushScore();
    }
  }

  void _flushScore() {
    if (!mounted || _pendingScore <= 0) return;
    final added = _pendingScore;
    final total = _pendingTotal;
    _pendingScore = 0;

    HapticFeedback.heavyImpact();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'score',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder:
          (_, __, ___) => _ScorePopup(
            added: added,
            total: total,
            label: _loc.pointsEarned,
            totalLabel: _loc.score,
          ),
      transitionBuilder:
          (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    );
  }

  void _toast(String text, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: error ? _C.red : _C.surfaceHi,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          elevation: 0,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _C.border),
          ),
        ),
      );
  }

  // ───────────────────────────────────────────────────────────────── build

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(
      context.watch<LanguageProvider>().currentLanguage,
    );
    final watchedCount =
        _media.where((m) => _watchedAt.containsKey(m.id)).length;
    final showStats = !_isLoading && _media.isNotEmpty;

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _AmbientGlowPainter()),
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: _C.accent,
              backgroundColor: _C.surface,
              onRefresh: _loadMedia,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: _Header(
                      title: loc.mediaTitle,
                      subtitle: loc.mediaDescription,
                      total: _media.length,
                      watched: watchedCount,
                      showStats: showStats,
                    ),
                  ),
                  ..._buildContent(loc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(AppLocalizations loc) {
    if (_isLoading) {
      return [
        SliverPadding(
          padding: _listPadding,
          sliver: SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, __) => const _SkeletonCard(),
          ),
        ),
      ];
    }

    if (_errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _StateView(
            icon: Icons.wifi_off_rounded,
            message: loc.failedToLoadMedia,
            actionLabel: loc.storiesRetry,
            onAction: _loadMedia,
          ),
        ),
      ];
    }

    if (_media.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _StateView(
            icon: Icons.video_library_outlined,
            message: loc.mediaEmpty,
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: _listPadding,
        sliver: SliverList.separated(
          itemCount: _media.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final media = _media[index];
            final at = _watchedAt[media.id];
            return _EntranceAnimation(
              key: ValueKey(media.id),
              index: index,
              child: _MediaCard(
                media: media,
                watched: at != null,
                unlocked: at != null && _isUnlocked(at),
                secondsLeft: at == null ? 0 : _secondsLeft(at),
                onTap: TapSound.withRequiredSound(() => _openVideo(media)),
                onLike: () => _onLikeTap(media),
              ),
            );
          },
        ),
      ),
    ];
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Header
// ═══════════════════════════════════════════════════════════════════════════

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.total,
    required this.watched,
    required this.showStats,
  });

  final String title;
  final String subtitle;
  final int total;
  final int watched;
  final bool showStats;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlassIconButton(
                icon: Icons.arrow_back_ios_new,
                onTap: TapSound.withRequiredSound(
                  () => Navigator.maybePop(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _C.textMuted,
                    fontSize: 13.5,
                    height: 1.6,
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child:
                      showStats
                          ? Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Row(
                              children: [
                                _StatPill(
                                  icon: Icons.play_circle_outline_rounded,
                                  value: '$total',
                                  color: _C.accent,
                                ),
                                const SizedBox(width: 8),
                                _StatPill(
                                  icon: Icons.visibility_outlined,
                                  value: '$watched / $total',
                                  color: _C.green,
                                ),
                              ],
                            ),
                          )
                          : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Media card
// ═══════════════════════════════════════════════════════════════════════════

class _MediaCard extends StatefulWidget {
  const _MediaCard({
    required this.media,
    required this.watched,
    required this.unlocked,
    required this.secondsLeft,
    required this.onTap,
    required this.onLike,
  });

  final MediaModel media;
  final bool watched;
  final bool unlocked;
  final int secondsLeft;
  final VoidCallback onTap;
  final VoidCallback onLike;

  @override
  State<_MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<_MediaCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final descRtl = detectStoryLanguage(media.description) == StoryLanguage.fa;
    final nameRtl = detectStoryLanguage(media.name) == StoryLanguage.fa;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: _C.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: widget.watched ? _C.green.withValues(alpha: 0.3) : _C.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: TapSound.withSound(widget.onTap),
          onHighlightChanged: (v) => setState(() => _pressed = v),
          splashColor: Colors.white.withValues(alpha: 0.04),
          highlightColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Thumbnail(path: media.thumbnail, watched: widget.watched),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      media.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection:
                          nameRtl ? TextDirection.rtl : TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    if (media.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        media.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textDirection:
                            descRtl ? TextDirection.rtl : TextDirection.ltr,
                        style: const TextStyle(
                          color: _C.textMuted,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _LikeButton(
                          count: media.likesCount,
                          liked: media.liked,
                          watched: widget.watched,
                          unlocked: widget.unlocked,
                          secondsLeft: widget.secondsLeft,
                          onTap: TapSound.withRequiredSound(widget.onLike),
                        ),
                        const Spacer(),
                        Icon(
                          widget.watched
                              ? Icons.check_circle_outline_rounded
                              : Icons.open_in_new_rounded,
                          color: widget.watched ? _C.green : _C.textFaint,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path, required this.watched});
  final String path;
  final bool watched;

  @override
  Widget build(BuildContext context) {
    final url = ApiService.instance.getMediaThumbnailUrl(path);

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _ThumbFallback(),
          if (url.isNotEmpty)
            Image.network(
              url,
              fit: BoxFit.cover,
              frameBuilder:
                  (context, child, frame, sync) =>
                      sync
                          ? child
                          : AnimatedOpacity(
                            opacity: frame == null ? 0 : 1,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut,
                            child: child,
                          ),
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          // Light dim on watched videos so new ones stand out
          if (watched) ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
          Center(
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.5),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          if (watched)
            PositionedDirectional(
              top: 10,
              start: 10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: _C.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: _C.surfaceHi,
      child: Center(
        child: Icon(Icons.movie_outlined, color: _C.textFaint, size: 34),
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({
    required this.count,
    required this.liked,
    required this.watched,
    required this.unlocked,
    required this.secondsLeft,
    required this.onTap,
  });

  final int count;
  final bool liked;
  final bool watched;
  final bool unlocked;
  final int secondsLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = unlocked && liked;
    final counting = watched && !unlocked;
    final fg =
        active
            ? _C.red
            : unlocked
            ? Colors.white70
            : counting
            ? _C.gold
            : Colors.white38;
    final icon =
        !watched
            ? Icons.lock_outline_rounded
            : counting
            ? Icons.hourglass_bottom_rounded
            : liked
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded;
    // While counting down, show the seconds left instead of the like count
    final label = counting ? '${secondsLeft}s' : '$count';

    return Material(
      color: active ? _C.red.withValues(alpha: 0.14) : _C.surfaceHi,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: TapSound.withSound(onTap),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder:
                    (child, anim) => ScaleTransition(
                      scale: CurvedAnimation(
                        parent: anim,
                        curve: Curves.elasticOut,
                      ),
                      child: child,
                    ),
                child: Icon(icon, key: ValueKey(icon), color: fg, size: 17),
              ),
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  label,
                  key: ValueKey(label),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Entrance animation (staggered fade + slide)
// ═══════════════════════════════════════════════════════════════════════════

class _EntranceAnimation extends StatelessWidget {
  const _EntranceAnimation({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delayMs = (70 * math.min(index, 6)).toInt();
    const animMs = 450;
    final totalMs = delayMs + animMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(delayMs / totalMs, 1, curve: Curves.easeOutCubic),
      child: child,
      builder:
          (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - t)),
              child: child,
            ),
          ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Skeleton with shimmer
// ═══════════════════════════════════════════════════════════════════════════

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return _Shimmer(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _C.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(color: _C.surfaceHi),
            ),
            Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bone(height: 16, widthFactor: 0.7),
                  SizedBox(height: 10),
                  _Bone(height: 12),
                  SizedBox(height: 6),
                  _Bone(height: 12, widthFactor: 0.5),
                  SizedBox(height: 14),
                  _Bone(height: 30, width: 64),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({required this.height, this.widthFactor = 1, this.width});
  final double height;
  final double widthFactor;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final bone = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: _C.surfaceHi,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return width != null
        ? bone
        : FractionallySizedBox(widthFactor: widthFactor, child: bone);
  }
}

class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});
  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder:
          (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback:
                (bounds) => LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                  stops: const [0.35, 0.5, 0.65],
                  transform: _SlideGradient(_controller.value),
                ).createShader(bounds),
            child: child,
          ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.t);
  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}

// ═══════════════════════════════════════════════════════════════════════════
// Empty / error state
// ═══════════════════════════════════════════════════════════════════════════

class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _C.textMuted, size: 44),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _C.textMuted,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: TapSound.withSound(onAction),
              style: FilledButton.styleFrom(
                backgroundColor: _C.accent,
                foregroundColor: _C.bg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                actionLabel!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Score popup — ring pulse + star burst + count-up. Tap anywhere to close.
// ═══════════════════════════════════════════════════════════════════════════

class _ScorePopup extends StatefulWidget {
  const _ScorePopup({
    required this.added,
    required this.total,
    required this.label,
    required this.totalLabel,
  });

  final int added;
  final int total;
  final String label;
  final String totalLabel;

  @override
  State<_ScorePopup> createState() => _ScorePopupState();
}

class _ScorePopupState extends State<_ScorePopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  // Staged timeline on one controller
  late final _pop = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.45, curve: Curves.elasticOut),
  );
  late final _burst = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.05, 0.85, curve: Curves.easeOutCubic),
  );
  late final _count = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.15, 0.65, curve: Curves.easeOutCubic),
  );
  late final _footer = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.55, 0.85, curve: Curves.easeOut),
  );

  late final Timer _autoClose;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _autoClose = Timer(const Duration(milliseconds: 2800), _close);
  }

  void _close() {
    if (_closed || !mounted) return; // never pop twice
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _autoClose.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: TapSound.withSound(_close),
      child: Center(
        child: SizedBox(
          width: 320,
          height: 340,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final pop = _pop.value;
              final added = (widget.added * _count.value).round();
              final fromTotal = widget.total - widget.added;
              final total = (fromTotal + widget.added * _count.value).round();

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Expanding gold rings
                  Positioned.fill(
                    child: CustomPaint(painter: _RingPainter(_burst.value)),
                  ),
                  // Star + dot burst
                  Positioned.fill(
                    child: CustomPaint(painter: _BurstPainter(_burst.value)),
                  ),
                  // Card
                  Transform.scale(
                    scale: pop,
                    child: Material(
                      color: _C.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: _C.gold.withValues(alpha: 0.5)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: _C.gold.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Transform.rotate(
                                angle: (1 - pop.clamp(0.0, 1.0)) * -1.2,
                                child: const Icon(
                                  Icons.star_rounded,
                                  color: _C.gold,
                                  size: 38,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '+$added',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: _C.gold,
                                fontSize: 46,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Opacity(
                              opacity: _footer.value,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _C.surfaceHi,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.totalLabel,
                                      style: const TextStyle(
                                        color: _C.textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$total',
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Two gold rings that expand and fade from the centre.
class _RingPainter extends CustomPainter {
  _RingPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final delay in const [0.0, 0.18]) {
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3 * (1 - p) + 0.5
            ..color = _C.gold.withValues(alpha: 0.55 * (1 - p));
      canvas.drawCircle(center, 50 + 120 * p, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

/// Stars and dots flying outward with a little gravity, then fading.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;

  static const _count = 22;
  // Fixed seed → same pattern every frame (no per-frame randomness)
  static final List<_Particle> _particles = () {
    final r = math.Random(7);
    return List.generate(_count, (i) {
      return _Particle(
        angle: (i / _count) * 2 * math.pi + r.nextDouble() * 0.4,
        distance: 90 + r.nextDouble() * 70,
        size: 4 + r.nextDouble() * 5,
        star: i.isEven,
        color: i % 3 == 0 ? _C.accent : _C.gold,
      );
    });
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final fade = (1 - t).clamp(0.0, 1.0);

    for (final p in _particles) {
      final d = p.distance * t;
      final pos =
          center +
          Offset(math.cos(p.angle) * d, math.sin(p.angle) * d + 40 * t * t);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      final s = p.size * (1 - t * 0.4);
      if (p.star) {
        canvas.drawPath(_starPath(pos, s, t * 3 + p.angle), paint);
      } else {
        canvas.drawCircle(pos, s * 0.55, paint);
      }
    }
  }

  static Path _starPath(Offset c, double r, double rot) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final a = rot + i * math.pi / 5 - math.pi / 2;
      final pt = c + Offset(math.cos(a) * radius, math.sin(a) * radius);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.star,
    required this.color,
  });
  final double angle;
  final double distance;
  final double size;
  final bool star;
  final Color color;
}

// ═══════════════════════════════════════════════════════════════════════════
// Background
// ═══════════════════════════════════════════════════════════════════════════

class _AmbientGlowPainter extends CustomPainter {
  const _AmbientGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final centerA = Offset(w * -0.10, h * 0.08);
    final paintA =
        Paint()
          ..shader = const RadialGradient(
            colors: [
              Color(0xFF0F2847),
              Color(0xFF0C1E36),
              Color(0xFF0A1628),
              Color(0xFF050C18),
              Color(0xFF020617),
            ],
            stops: [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: w * 1.6));
    canvas.drawRect(Offset.zero & size, paintA);

    final centerB = Offset(w * 1.08, h * 0.92);
    final paintB =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = const RadialGradient(
            colors: [
              Color(0xFF1E1145),
              Color(0xFF130D30),
              Color(0xFF0A071C),
              Color(0xFF040310),
              Color(0xFF020617),
            ],
            stops: [0.0, 0.28, 0.55, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerB, radius: w * 1.65));
    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
