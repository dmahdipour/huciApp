import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  // Palette
  static const _accent = Color(0xFFB388FF);
  static const _accentDeep = Color(0xFF7C4DFF);
  static const _gold = Color(0xFFFFD54F);
  static const _cardFill = Color(0x14FFFFFF); // ~8% white
  static const _cardBorder = Color(0x26FFFFFF); // ~15% white

  static const List<IconData> _streamIcons = [
    Icons.workspace_premium_rounded,
    Icons.shopping_bag_rounded,
    Icons.campaign_rounded,
    Icons.card_membership_rounded,
    Icons.handshake_rounded,
    Icons.auto_awesome_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(currentLanguage);
    final streams = loc.incomeStreams;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF080B12),
            Color(0xFF100E22),
            Color(0xFF18123A),
            Color(0xFF20164E),
            Color(0xFF281A62),
          ],
          stops: [0.0, 0.2, 0.4, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topLeft,
              radius: 1.5,
              colors: [Colors.white.withOpacity(0.05), Colors.transparent],
            ),
          ),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ---------- Hero ----------
                    _FadeSlideIn(
                      index: 0,
                      child: _HeroBanner(subtitle: loc.incomesSubtitle),
                    ),
                    const SizedBox(height: 28),

                    // ---------- Title + intro ----------
                    _FadeSlideIn(
                      index: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.incomesTitle,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_accent, _accentDeep],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            loc.incomesIntroText,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.88),
                              fontSize: 14.5,
                              height: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ---------- Revenue streams ----------
                    for (int i = 0; i < streams.length; i++) ...[
                      _FadeSlideIn(
                        index: i + 2,
                        child: _StreamCard(
                          number: _formatIncomeNumber(i + 1, currentLanguage),
                          icon: _streamIcons[i % _streamIcons.length],
                          title: streams[i].title,
                          description: streams[i].description,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 14),

                    // ---------- Conclusion ----------
                    _FadeSlideIn(
                      index: streams.length + 2,
                      child: _ConclusionCard(text: loc.incomesConclusion),
                    ),
                    const SizedBox(height: 18),

                    // ---------- Call to action ----------
                    _FadeSlideIn(
                      index: streams.length + 3,
                      child: _CallToAction(text: loc.incomesCallToAction),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatIncomeNumber(int number, AppLanguage language) {
  if (language != AppLanguage.fa) return number.toString().padLeft(2, '0');

  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  return number.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => persianDigits[int.parse(match[0]!)],
  );
}

// =====================================================================
// Hero banner: image with gradient overlay + subtitle
// =====================================================================
class _HeroBanner extends StatelessWidget {
  final String subtitle;
  const _HeroBanner({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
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
              'assets/img/incomes.jpg',
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    color: const Color(0xFF20164E),
                    child: Icon(
                      Icons.payments_rounded,
                      size: 56,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.3, 1.0],
                  colors: [
                    Colors.transparent,
                    const Color(0xFF100E22).withOpacity(0.94),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [MyWidget._accent, MyWidget._accentDeep],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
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
// Revenue stream card
// =====================================================================
class _StreamCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String description;

  const _StreamCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MyWidget._cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MyWidget._cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  MyWidget._accent.withOpacity(0.28),
                  MyWidget._accentDeep.withOpacity(0.18),
                ],
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: MyWidget._accent.withOpacity(0.4)),
            ),
            child: Icon(icon, color: MyWidget._accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      number,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.22),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.82),
                    fontSize: 14,
                    height: 1.7,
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
// Conclusion: highlighted summary card
// =====================================================================
class _ConclusionCard extends StatelessWidget {
  final String text;
  const _ConclusionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            MyWidget._accentDeep.withOpacity(0.45),
            MyWidget._accent.withOpacity(0.18),
          ],
        ),
        border: Border.all(color: MyWidget._accent.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: MyWidget._accentDeep.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.lightbulb_rounded,
              color: MyWidget._gold,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.75,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Call to action: centered pill with glow
// =====================================================================
class _CallToAction extends StatelessWidget {
  final String text;
  const _CallToAction({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [MyWidget._accentDeep, Color(0xFF9C6BFF)],
        ),
        boxShadow: [
          BoxShadow(
            color: MyWidget._accentDeep.withOpacity(0.45),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.rocket_launch_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Staggered fade + slide-up entrance
// =====================================================================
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
