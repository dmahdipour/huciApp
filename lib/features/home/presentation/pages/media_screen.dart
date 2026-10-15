import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/media_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  static const _watchedKey = 'media_watched_at';

  // 💡 INVISIBLE COUNTDOWN: 5 seconds, no visible timer
  static const int _unlockSeconds = 5;

  bool _isLoading = true;
  String? _errorMessage;
  List<MediaModel> _media = [];
  Map<int, int> _watchedAt = {};
  Timer? _ticker;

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
        setState(() {
          _watchedAt = map.map(
            (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
          );
        });
      } catch (_) {}
    }
    _startTickerIfNeeded();
    await _loadMedia();
  }

  Future<void> _loadMedia() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.instance.getMedia();
    if (!mounted) return;

    if (response.success && response.data is List) {
      setState(() {
        _media =
            (response.data as List)
                .map((e) => MediaModel.fromJson(e as Map<String, dynamic>))
                .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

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
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _ticker?.cancel();
        return;
      }
      setState(() {});
      if (!_watchedAt.values.any((v) => !_isUnlocked(v))) {
        _ticker?.cancel();
      }
    });
  }

  Future<void> _openVideo(MediaModel media) async {
    final activeId = _activeVideoId;
    if (activeId != null && activeId != media.id) {
      final loc = AppLocalizations(
        Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
      );
      _toast(loc.finishCurrentVideo);
      return;
    }

    try {
      await launchUrl(
        Uri.parse(media.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}

    if (!_watchedAt.containsKey(media.id)) {
      // 💡 Call watchMedia API to get score
      final response = await ApiService.instance.watchMedia(mediaId: media.id);

      if (response.success && mounted) {
        final scoreData = response.data;
        final newScore = scoreData is Map ? scoreData['score'] as int? : null;

        if (newScore != null) {
          final userProvider = Provider.of<UserProvider>(
            context,
            listen: false,
          );
          await userProvider.updateScore(newScore);

          final loc = AppLocalizations(
            Provider.of<LanguageProvider>(
              context,
              listen: false,
            ).currentLanguage,
          );
          _toast('${loc.pointsEarned}: +$newScore');
        }
      }

      setState(() {
        _watchedAt[media.id] = DateTime.now().millisecondsSinceEpoch;
      });
      await _persistWatched();
      _startTickerIfNeeded();
    }
  }

  Future<void> _persistWatched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _watchedKey,
      jsonEncode(_watchedAt.map((k, v) => MapEntry(k.toString(), v))),
    );
  }

  Future<void> _toggleLike(MediaModel media) async {
    final watchedAt = _watchedAt[media.id];
    if (watchedAt == null || !_isUnlocked(watchedAt)) return;

    final response = await ApiService.instance.likeMedia(mediaId: media.id);
    if (!mounted) return;

    if (response.success) {
      setState(() {
        final i = _media.indexWhere((m) => m.id == media.id);
        if (i != -1) {
          final m = _media[i];
          final nowLiked = !m.liked;
          _media[i] = MediaModel(
            id: m.id,
            name: m.name,
            thumbnail: m.thumbnail,
            description: m.description,
            url: m.url,
            likesCount: m.likesCount + (nowLiked ? 1 : -1),
            liked: nowLiked,
          );
        }
      });
    } else {
      final loc = AppLocalizations(
        Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
      );
      _toast(loc.reportError, error: true);
    }
  }

  void _toast(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor:
            error ? const Color(0xFFEF4444) : const Color(0xFF334155),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required bool active,
  }) {
    final main = active ? const Color(0xFFEF4444) : Colors.white30;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:
            active
                ? const Color(0xFFEF4444).withOpacity(0.15)
                : const Color(0xFF1e293b).withOpacity(0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color:
              active
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF334155).withOpacity(0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: main, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: main,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, localizations),
                Expanded(
                  child:
                      _isLoading
                          ? _buildSkeleton()
                          : _errorMessage != null
                          ? _buildState(
                            localizations.failedToLoadMedia,
                            true,
                            localizations,
                          )
                          : _media.isEmpty
                          ? _buildState(
                            localizations.mediaEmpty,
                            false,
                            localizations,
                          )
                          : RefreshIndicator(
                            color: const Color(0xFF00CED1),
                            backgroundColor: const Color(0xFF0f172a),
                            onRefresh: _loadMedia,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                              itemCount: _media.length,
                              itemBuilder:
                                  (context, index) =>
                                      _buildCard(_media[index], localizations),
                            ),
                          ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              localizations.mediaTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.play_circle_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(MediaModel media, AppLocalizations localizations) {
    final watchedAt = _watchedAt[media.id];
    final watched = watchedAt != null;
    final unlocked = watched && _isUnlocked(watchedAt);
    final descRtl = detectStoryLanguage(media.description) == StoryLanguage.fa;

    return GestureDetector(
      onTap: () => _openVideo(media),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0f172a).withOpacity(0.85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF334155).withOpacity(0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MediaThumbnail(path: media.thumbnail),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (media.description.isNotEmpty)
                    Text(
                      media.description,
                      textDirection:
                          descRtl ? TextDirection.rtl : TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                        height: 1.6,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (!watched)
                        // 💡 STATE 1 — never tapped: locked
                        GestureDetector(
                          onTap: () => _toast(localizations.watchToLike),
                          child: _chip(
                            icon: Icons.lock_outline_rounded,
                            label: '${media.likesCount}',
                            active: false,
                          ),
                        )
                      else if (!unlocked)
                        // 💡 STATE 2 — INVISIBLE countdown: locked for 5 seconds, no timer shown
                        GestureDetector(
                          onTap: () => _toast(localizations.likeUnlocksIn),
                          child: _chip(
                            icon: Icons.lock_clock,
                            label: '${media.likesCount}',
                            active: false,
                          ),
                        )
                      else
                        // 💡 STATE 3 — unlocked: real toggle
                        InkWell(
                          onTap: () => _toggleLike(media),
                          borderRadius: BorderRadius.circular(10),
                          child: _chip(
                            icon:
                                media.liked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                            label: '${media.likesCount}',
                            active: media.liked,
                          ),
                        ),
                      const SizedBox(width: 8),
                      if (watched)
                        const Icon(
                          Icons.visibility_rounded,
                          color: Color(0xFF10B981),
                          size: 16,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildState(
    String text,
    bool showRetry,
    AppLocalizations localizations,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0f172a),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: const Icon(
              Icons.video_library_outlined,
              color: Color(0xFF64748B),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          if (showRetry) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadMedia,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                localizations.storiesRetry,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: 4,
      itemBuilder:
          (context, index) => Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0f172a).withOpacity(0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF334155).withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 96,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF141E33),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _SkeletonLine(height: 14),
                      SizedBox(height: 8),
                      _SkeletonLine(height: 10),
                      SizedBox(height: 6),
                      _SkeletonLine(height: 10, widthFactor: 0.6),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _MediaThumbnail extends StatelessWidget {
  final String path;
  const _MediaThumbnail({required this.path});

  Widget _fallback() => Container(
    color: const Color(0xFF141E33),
    child: const Center(
      child: Icon(Icons.movie_rounded, color: Color(0xFF334155), size: 28),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final url = ApiService.instance.getMediaThumbnailUrl(path);
    return SizedBox(
      width: 96,
      height: 64,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  url.isEmpty
                      ? _fallback()
                      : Image.network(
                        url,
                        fit: BoxFit.cover,
                        loadingBuilder:
                            (c, child, p) => p == null ? child : _fallback(),
                        errorBuilder: (c, e, s) => _fallback(),
                      ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  final double height;
  final double widthFactor;
  const _SkeletonLine({required this.height, this.widthFactor = 1.0});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(height: height, color: const Color(0xFF1E293B)),
    );
  }
}

class _AmbientGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerA = Offset(w * -0.10, h * 0.08);
    final radiusA = w * 1.6;
    final paintA =
        Paint()
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF0F2847),
              Color(0xFF0C1E36),
              Color(0xFF0A1628),
              Color(0xFF050C18),
              Color(0xFF020617),
            ],
            stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));
    canvas.drawRect(Offset.zero & size, paintA);
    final centerB = Offset(w * 1.08, h * 0.92);
    final radiusB = w * 1.65;
    final paintB =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF1E1145),
              Color(0xFF130D30),
              Color(0xFF0A071C),
              Color(0xFF040310),
              Color(0xFF020617),
            ],
            stops: const [0.0, 0.28, 0.55, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));
    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
