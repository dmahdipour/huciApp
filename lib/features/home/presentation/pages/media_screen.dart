import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/media_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';

// ═══════════════════════════════════════════════════════════════════════════
// Palette
// ═══════════════════════════════════════════════════════════════════════════

abstract final class _C {
  static const bg = Color(0xFF020617);
  static const surface = Color(0xFF0F172A);
  static const surfaceHi = Color(0xFF1E293B);
  static const textMuted = Color(0xFF94A3B8);
  static const textFaint = Color(0xFF64748B);
  static const accent = Color(0xFF00CED1);
  static const blue = Color(0xFF3B82F6);
  static const red = Color(0xFFEF4444);
  static const violet = Color(0xFF8B5CF6);
  static const green = Color(0xFF10B981);
  static const gold = Color(0xFFFFD700);
}

// ═══════════════════════════════════════════════════════════════════════════
// Screen
// ═══════════════════════════════════════════════════════════════════════════

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  static const _watchedKey = 'media_watched_at';
  static const int _unlockSeconds = 5;
  static const _listPadding = EdgeInsets.fromLTRB(20, 4, 20, 32);

  bool _isLoading = true;
  String? _errorMessage;
  List<MediaModel> _media = [];
  Map<int, int> _watchedAt = {};
  final Set<int> _opening = {};
  final Set<int> _liking = {};
  Timer? _ticker;

  AppLocalizations get _loc => AppLocalizations(
    Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
  );

  // ───────────────────────────────────────────────────────────── lifecycle

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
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
      try {
        await launchUrl(
          Uri.parse(media.url),
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {}

      if (!mounted || _watchedAt.containsKey(media.id)) return;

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
      await userProvider.updateScore(userProvider.score + addedScore);
      if (mounted) _showScoreGained(addedScore);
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

  void _showScoreGained(int score) {
    HapticFeedback.heavyImpact();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder:
          (_) => _ScoreGainedDialog(score: score, label: _loc.pointsEarned),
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
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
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
            separatorBuilder: (_, __) => const SizedBox(height: 18),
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
          separatorBuilder: (_, __) => const SizedBox(height: 18),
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
                onTap: () => _openVideo(media),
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
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _GlassIconButton(
                icon: Icons.arrow_back_rounded, // mirrors in RTL
                onTap: () => Navigator.maybePop(context),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_C.red, _C.violet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: _C.violet.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_circle_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _C.textMuted,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child:
                      showStats
                          ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Row(
                              children: [
                                _StatPill(
                                  icon: Icons.play_circle_outline_rounded,
                                  value: '$total',
                                  color: _C.accent,
                                ),
                                const SizedBox(width: 8),
                                _StatPill(
                                  icon: Icons.visibility_rounded,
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

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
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
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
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
    required this.onTap,
    required this.onLike,
  });

  final MediaModel media;
  final bool watched;
  final bool unlocked;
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

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: _C.surface.withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color:
                  widget.watched
                      ? _C.green.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            splashColor: Colors.white.withValues(alpha: 0.04),
            highlightColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Thumbnail(path: media.thumbnail, watched: widget.watched),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        media.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      if (media.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          media.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textDirection:
                              descRtl ? TextDirection.rtl : TextDirection.ltr,
                          style: const TextStyle(
                            color: _C.textMuted,
                            fontSize: 13,
                            height: 1.55,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _LikeButton(
                            count: media.likesCount,
                            liked: media.liked,
                            watched: widget.watched,
                            unlocked: widget.unlocked,
                            onTap: widget.onLike,
                          ),
                          const Spacer(),
                          Icon(
                            widget.watched
                                ? Icons.visibility_rounded
                                : Icons.arrow_forward_rounded,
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
          // Bottom scrim for depth
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.55),
                ],
                stops: const [0.45, 1.0],
              ),
            ),
          ),
          Center(
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.45),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          if (watched)
            PositionedDirectional(
              top: 12,
              start: 12,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: _C.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _C.green.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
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
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF141E33), Color(0xFF1A1438)],
        ),
      ),
      child: Center(
        child: Icon(Icons.movie_rounded, color: Color(0xFF334155), size: 36),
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
    required this.onTap,
  });

  final int count;
  final bool liked;
  final bool watched;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = unlocked && liked;
    final fg =
        active
            ? _C.red
            : unlocked
            ? Colors.white70
            : Colors.white38;
    final icon =
        !watched
            ? Icons.lock_outline_rounded
            : !unlocked
            ? Icons.lock_clock
            : liked
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color:
              active
                  ? _C.red.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                active
                    ? _C.red.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.08),
          ),
        ),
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
                '$count',
                key: ValueKey(count),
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
              offset: Offset(0, 24 * (1 - t)),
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
          color: _C.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(color: _C.surfaceHi),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bone(height: 16, widthFactor: 0.7),
                  SizedBox(height: 10),
                  _Bone(height: 12),
                  SizedBox(height: 6),
                  _Bone(height: 12, widthFactor: 0.5),
                  SizedBox(height: 16),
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
                    Colors.white.withValues(alpha: 0.07),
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
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _C.accent.withValues(alpha: 0.15),
                  _C.violet.withValues(alpha: 0.15),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Icon(icon, color: _C.textMuted, size: 38),
          ),
          const SizedBox(height: 20),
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
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_C.blue, _C.violet]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _C.blue.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onAction,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          actionLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Score dialog (closes itself — can never pop the wrong route)
// ═══════════════════════════════════════════════════════════════════════════

class _ScoreGainedDialog extends StatefulWidget {
  const _ScoreGainedDialog({required this.score, required this.label});
  final int score;
  final String label;

  @override
  State<_ScoreGainedDialog> createState() => _ScoreGainedDialogState();
}

class _ScoreGainedDialogState extends State<_ScoreGainedDialog> {
  late final Timer _autoClose;

  @override
  void initState() {
    super.initState();
    _autoClose = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _autoClose.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const _ParticleBurst(),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 26),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF26263A), Color(0xFF16162A)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _C.gold, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: _C.gold.withValues(alpha: 0.4),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: _C.gold, size: 58),
                  const SizedBox(height: 10),
                  // Counts up from 0 → score
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: widget.score),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder:
                        (_, value, __) => Text(
                          '+$value',
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: _C.gold,
                            fontFeatures: [FontFeature.tabularFigures()],
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Background + particles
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

class _ParticleBurst extends StatefulWidget {
  const _ParticleBurst();

  @override
  State<_ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<_ParticleBurst>
    with SingleTickerProviderStateMixin {
  static const _count = 30;

  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 1200),
    vsync: this,
  )..forward();
  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutExpo,
  );

  final _random = math.Random();
  late final _angles = List.generate(
    _count,
    (_) => _random.nextDouble() * 2 * math.pi,
  );
  late final _distances = List.generate(
    _count,
    (_) => 80 + _random.nextDouble() * 140,
  );
  late final _sizes = List.generate(
    _count,
    (_) => 16 + _random.nextDouble() * 20,
  );
  late final _rotations = List.generate(
    _count,
    (_) => _random.nextDouble() * 2 * math.pi,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final t = _animation.value;
          return Stack(
            alignment: Alignment.center,
            children: List.generate(_count, (i) {
              final distance = _distances[i] * t;
              return Transform.translate(
                offset: Offset(
                  math.cos(_angles[i]) * distance,
                  math.sin(_angles[i]) * distance,
                ),
                child: Transform.rotate(
                  angle: _rotations[i] + t * 2,
                  child: Opacity(
                    opacity: (1.0 - t).clamp(0.0, 1.0),
                    child: Icon(
                      Icons.star_rounded,
                      color: _C.gold,
                      size: _sizes[i] * (1 - t * 0.5),
                      shadows: const [Shadow(color: _C.gold, blurRadius: 12)],
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
