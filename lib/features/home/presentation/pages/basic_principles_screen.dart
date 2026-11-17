import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/principles_data.dart';

class BasicPrinciplesScreen extends StatelessWidget {
  const BasicPrinciplesScreen({super.key});

  // Palette
  static const _accent = Color(0xFF4FC3F7);
  static const _accentDeep = Color(0xFF1976D2);
  static const _cardFill = Color(0x14FFFFFF); // ~8% white
  static const _cardBorder = Color(0x26FFFFFF); // ~15% white

  static const List<IconData> _sectionIcons = [
    Icons.favorite_rounded,
    Icons.center_focus_strong_rounded,
    Icons.shield_rounded,
    Icons.forum_rounded,
    Icons.auto_stories_rounded,
    Icons.gavel_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final data = basicPrinciplesData(currentLanguage);

    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF080B12),
            Color(0xFF0D2530),
            Color(0xFF123F4E),
            Color(0xFF17596C),
            Color(0xFF1C738A),
          ],
          stops: [0.0, 0.2, 0.4, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ---------- Header ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  children: [
                    Text(
                      localizations.basicPrinciples,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 3,
                      decoration: BoxDecoration(
                        color: _accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ---------- Hero ----------
                  _FadeSlideIn(index: 0, child: _HeroBanner(title: data.title)),
                  const SizedBox(height: 20),

                  // ---------- Intro ----------
                  if (data.introParagraphs.isNotEmpty)
                    _FadeSlideIn(
                      index: 1,
                      child: _GlassCard(
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 3,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [_accent, _accentDeep],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (
                                      int i = 0;
                                      i < data.introParagraphs.length;
                                      i++
                                    )
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom:
                                              i ==
                                                      data
                                                              .introParagraphs
                                                              .length -
                                                          1
                                                  ? 0
                                                  : 12,
                                        ),
                                        child: Text(
                                          data.introParagraphs[i],
                                          textAlign: TextAlign.start,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.92,
                                            ),
                                            fontSize: 14.5,
                                            height: 1.75,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // ---------- Sections ----------
                  for (int i = 0; i < data.sections.length; i++) ...[
                    _FadeSlideIn(
                      index: i + 2,
                      child: _SectionCard(
                        number: _formatSectionNumber(i + 1, currentLanguage),
                        icon: _sectionIcons[i % _sectionIcons.length],
                        title: data.sections[i].title,
                        points: data.sections[i].points,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 10),

                  // ---------- Final thought ----------
                  _FadeSlideIn(
                    index: data.sections.length + 2,
                    child: _FinalThought(text: data.finalThought),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatSectionNumber(int number, AppLanguage language) {
  if (language != AppLanguage.fa) return number.toString().padLeft(2, '0');

  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  return number.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => persianDigits[int.parse(match[0]!)],
  );
}

// =====================================================================
// Hero banner: image with gradient overlay + title badge
// =====================================================================
class _HeroBanner extends StatelessWidget {
  final String title;
  const _HeroBanner({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/img/basicprinciple.jpg',
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    color: const Color(0xFF123F4E),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 56,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
            ),
            // Dark fade so the title is always readable
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 1.0],
                  colors: [
                    Colors.transparent,
                    const Color(0xFF080B12).withOpacity(0.92),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          BasicPrinciplesScreen._accent,
                          BasicPrinciplesScreen._accentDeep,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Section card: icon header + numbered badge + check-style points
// =====================================================================
class _SectionCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final List<String> points;

  const _SectionCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BasicPrinciplesScreen._accent.withOpacity(0.18),
                  Colors.transparent,
                ],
              ),
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: BasicPrinciplesScreen._accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: BasicPrinciplesScreen._accent.withOpacity(0.35),
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: BasicPrinciplesScreen._accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  number,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.25),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          // Points
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final point in points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 17,
                            color: BasicPrinciplesScreen._accent.withOpacity(
                              0.9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            point,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.86),
                              fontSize: 14,
                              height: 1.65,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Final thought: highlighted quote card
// =====================================================================
class _FinalThought extends StatelessWidget {
  final String text;
  const _FinalThought({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            BasicPrinciplesScreen._accentDeep.withOpacity(0.55),
            BasicPrinciplesScreen._accent.withOpacity(0.25),
          ],
        ),
        border: Border.all(
          color: BasicPrinciplesScreen._accent.withOpacity(0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: BasicPrinciplesScreen._accentDeep.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.format_quote_rounded,
            color: Colors.white.withOpacity(0.7),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              height: 1.75,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Shared helpers
// =====================================================================
class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: BasicPrinciplesScreen._cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BasicPrinciplesScreen._cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Staggered fade + slide-up entrance.
class _FadeSlideIn extends StatelessWidget {
  final int index;
  final Widget child;
  const _FadeSlideIn({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + index * 90),
      curve: Curves.easeOutCubic,
      builder:
          (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 24),
              child: child,
            ),
          ),
      child: child,
    );
  }
}
