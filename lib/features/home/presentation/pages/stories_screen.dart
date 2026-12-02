import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/core/providers/music_provider.dart';
import 'package:telegram_bot/core/utils/page_music.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import 'story_detail_screen.dart';
import 'report_bottom_sheet.dart';
import '../../../../core/utils/tap_sound.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> with PageMusic {
  // Palette — flat surfaces, accent only per language
  static const _surface = Color(0xFF0F172A);
  static const _border = Color(0x1AFFFFFF); // ~10% white
  static const _muted = Color(0x99FFFFFF); // ~60% white
  static const _primary = Color(0xFF3B82F6);

  bool _isLoading = true;
  String? _errorMessage;
  List<StoryModel> _stories = [];

  @override
  AppMusic get pageMusic => AppMusic.play;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.instance.getStories();
    if (!mounted) return;

    if (response.success && response.data is List) {
      final all =
          (response.data as List)
              .map((e) => StoryModel.fromJson(e as Map<String, dynamic>))
              .where((s) => s.status == 1)
              .toList();
      setState(() {
        _stories = all;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  List<StoryLanguage> _languageOrder(AppLanguage language) =>
      switch (language) {
        AppLanguage.fa => const [
          StoryLanguage.fa,
          StoryLanguage.en,
          StoryLanguage.fr,
        ],
        AppLanguage.en => const [
          StoryLanguage.en,
          StoryLanguage.fr,
          StoryLanguage.fa,
        ],
        AppLanguage.fr => const [
          StoryLanguage.fr,
          StoryLanguage.en,
          StoryLanguage.fa,
        ],
      };

  static Color _accentFor(StoryLanguage lang) => switch (lang) {
    StoryLanguage.fa => const Color(0xFF00CED1),
    StoryLanguage.en => const Color(0xFF3B82F6),
    StoryLanguage.fr => const Color(0xFFF59E0B),
  };

  // Native language names — readable by speakers of each language,
  // so no localization keys are needed.
  static String _languageName(StoryLanguage lang) => switch (lang) {
    StoryLanguage.fa => 'فارسی',
    StoryLanguage.en => 'English',
    StoryLanguage.fr => 'Français',
  };

  static AppLanguage _appLanguageFor(StoryLanguage language) =>
      switch (language) {
        StoryLanguage.fa => AppLanguage.fa,
        StoryLanguage.en => AppLanguage.en,
        StoryLanguage.fr => AppLanguage.fr,
      };

  void _openStory(StoryModel story) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StoryDetailScreen(story: story)),
    );
  }

  void _reportStory(StoryModel story) {
    HapticFeedback.mediumImpact();
    ReportBottomSheet.show(context, storyId: story.id);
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
                _buildHeader(localizations),
                Expanded(
                  child:
                      _isLoading
                          ? _buildSkeleton()
                          : _errorMessage != null
                          ? _buildState(
                            icon: Icons.cloud_off_outlined,
                            text: localizations.failedToLoadStories,
                            showRetry: true,
                            localizations: localizations,
                          )
                          : _stories.isEmpty
                          ? _buildState(
                            icon: Icons.menu_book_outlined,
                            text: localizations.noStoriesAvailable,
                            showRetry: false,
                            localizations: localizations,
                          )
                          : RefreshIndicator(
                            color: _primary,
                            backgroundColor: _surface,
                            onRefresh: _loadStories,
                            child: _buildList(currentLanguage),
                          ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────────
  Widget _buildHeader(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 12),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: TapSound.withRequiredSound(() => Navigator.pop(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.storiesTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!_isLoading && _errorMessage == null) ...[
                  const SizedBox(height: 2),
                  Text(
                    localizations.storiesCount(_stories.length),
                    style: const TextStyle(color: _muted, fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── LIST (grouped by language) ──────────────────────────────
  Widget _buildList(AppLanguage appLanguage) {
    final items = <Widget>[];
    var animIndex = 0;

    for (final lang in _languageOrder(appLanguage)) {
      final group = _stories.where((s) => s.language == lang).toList();
      if (group.isEmpty) continue;

      items.add(
        _Entrance(
          index: animIndex++,
          child: _SectionLabel(
            name: _languageName(lang),
            count: group.length,
            localizations: AppLocalizations(_appLanguageFor(lang)),
            color: _accentFor(lang),
            topPadding: items.isEmpty ? 4 : 20,
          ),
        ),
      );
      for (final story in group) {
        items.add(
          _Entrance(
            index: animIndex++,
            child: _StoryCard(
              key: ValueKey(story.id),
              story: story,
              localizations: AppLocalizations(_appLanguageFor(story.language)),
              accent: _accentFor(story.language),
              onTap: TapSound.withRequiredSound(() => _openStory(story)),
              onLongPress: () => _reportStory(story),
            ),
          ),
        );
      }
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: items,
    );
  }

  // ── STATES ──────────────────────────────────────────────────
  Widget _buildState({
    required IconData icon,
    required String text,
    required bool showRetry,
    required AppLocalizations localizations,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _muted, size: 44),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 14, height: 1.6),
            ),
            if (showRetry) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: TapSound.withSound(_loadStories),
                style: FilledButton.styleFrom(
                  backgroundColor: _primary,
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
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── SKELETON ────────────────────────────────────────────────
  Widget _buildSkeleton() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: SizedBox(width: 90, height: 14, child: _ShimmerBox()),
        ),
        for (int i = 0; i < 6; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.55,
                  child: _ShimmerBox(height: 14),
                ),
                SizedBox(height: 10),
                _ShimmerBox(height: 10),
                SizedBox(height: 6),
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: _ShimmerBox(height: 10),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── SECTION LABEL ─────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String name;
  final int count;
  final AppLocalizations localizations;
  final Color color;
  final double topPadding;

  const _SectionLabel({
    required this.name,
    required this.count,
    required this.localizations,
    required this.color,
    required this.topPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            localizations.formatNumber(count),
            style: const TextStyle(
              color: _StoriesScreenState._muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── STORY CARD ────────────────────────────────────────────────
class _StoryCard extends StatefulWidget {
  final StoryModel story;
  final AppLocalizations localizations;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _StoryCard({
    super.key,
    required this.story,
    required this.localizations,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<_StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<_StoryCard> {
  int? _sentenceCount;

  @override
  void initState() {
    super.initState();
    _sentenceCount = widget.story.sentenceCount;
    if (_sentenceCount == null) _loadSentenceCount();
  }

  Future<void> _loadSentenceCount() async {
    final response = await ApiService.instance.getStorySentences(
      storyId: widget.story.id,
    );
    if (!mounted) return;

    if (!response.success || response.data is! Map) {
      debugPrint(
        'Could not load sentence count for story ${widget.story.id}: '
        '${response.message}',
      );
      return;
    }

    final data = response.data as Map;
    final rawCount = data['sentence_count'];
    final count =
        rawCount is num
            ? rawCount.toInt()
            : rawCount is String
            ? int.tryParse(rawCount)
            : null;
    if (count == null) {
      debugPrint(
        'Story sentence response omitted sentence_count for '
        'story ${widget.story.id}.',
      );
      return;
    }

    setState(() => _sentenceCount = count);
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final sentenceCount = _sentenceCount;
    final isRtl = story.language == StoryLanguage.fa;
    final radius = BorderRadius.circular(14);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      // Whole card follows the story's language, so the accent strip
      // and chevron land on the correct side for Persian stories.
      child: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Material(
          color: _StoriesScreenState._surface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: TapSound.withSound(widget.onTap),
            onLongPress: widget.onLongPress,
            splashColor: widget.accent.withOpacity(0.12),
            highlightColor: widget.accent.withOpacity(0.06),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: _StoriesScreenState._border),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Accent strip on the start edge
                    Container(width: 4, color: widget.accent),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          14,
                          8,
                          14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    story.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (sentenceCount != null) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.localizations.sentencesCount(
                                      sentenceCount,
                                    ),
                                    style: const TextStyle(
                                      color: Color(0x99FFFFFF),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              story.firstSentence,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                                height: 1.65,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // chevron_right flips automatically in RTL
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 10),
                      child: Icon(
                        Icons.chevron_right,
                        color: Colors.white30,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── ENTRANCE ANIMATION ────────────────────────────────────────
class _Entrance extends StatefulWidget {
  final Widget child;
  final int index;
  const _Entrance({required this.child, required this.index});

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 50 * widget.index.clamp(0, 8)), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

// ── SHIMMER BOX ───────────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  final double radius;
  const _ShimmerBox({this.width, this.height, this.radius = 6});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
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
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + 2.0 * t, 0),
              end: Alignment(1.0 + 2.0 * t, 0),
              colors: const [
                Color(0xFF141E33),
                Color(0xFF22324F),
                Color(0xFF141E33),
              ],
            ),
          ),
        );
      },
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
          ..shader = const RadialGradient(
            colors: [
              Color(0xFF0F2847),
              Color(0xFF0C1E36),
              Color(0xFF0A1628),
              Color(0xFF050C18),
              Color(0xFF020617),
            ],
            stops: [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));
    canvas.drawRect(Offset.zero & size, paintA);
    final centerB = Offset(w * 1.08, h * 0.92);
    final radiusB = w * 1.65;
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
          ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));
    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
