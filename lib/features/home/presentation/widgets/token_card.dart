import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/utils/zodiac_utils.dart';

class TokenCard extends StatelessWidget {
  const TokenCard({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 Get the correct zodiac sign from the full date (not just month)
    final sign = ZodiacUtil.fromDateTime(DateTime.now());

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final token = userProvider.token;

        return Column(
          children: [
            // Token label with dynamic value
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFFF59E0B).withOpacity(0.08),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.toll_rounded,
                    color: const Color(0xFFFBBF24),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'TOKEN: $token',
                    style: const TextStyle(
                      color: Color(0xFFFBBF24),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Zodiac card
            Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF22D3EE).withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF06B6D4).withOpacity(0.1),
                    blurRadius: 24,
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: const Color(0xFF0C1220).withOpacity(0.6),
                    blurRadius: 1,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.5),
                child: Stack(
                  children: [
                    // Background
                    Container(color: const Color(0xFF020617)),
                    // Zodiac GIFs are numbered in zodiac-sign order.
                    Positioned.fill(
                      child: Image.asset(
                        sign.gifAsset,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        gaplessPlayback: true,
                        errorBuilder: (context, error, stackTrace) {
                          debugPrint('Zodiac error: $error');
                          return Center(
                            child: ShaderMask(
                              shaderCallback:
                                  (bounds) => const LinearGradient(
                                    colors: [
                                      Color(0xFF22D3EE),
                                      Color(0xFF8B5CF6),
                                    ],
                                  ).createShader(bounds),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Subtle inner vignette
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.5),
                          gradient: RadialGradient(
                            colors: [
                              Colors.transparent,
                              const Color(0xFF020617).withOpacity(0.3),
                            ],
                            stops: const [0.6, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
