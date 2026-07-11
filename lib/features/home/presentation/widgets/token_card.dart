// import 'package:flutter/material.dart';

// class TokenCard extends StatelessWidget {
//   const TokenCard({super.key});

//   // Get current month as two-digit string
//   String get _currentMonthCode {
//     final month = DateTime.now().month;
//     return month.toString().padLeft(2, '0');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const Text(
//           'TOKEN: 0',
//           style: TextStyle(
//             color: Color.fromARGB(255, 238, 184, 6),
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             letterSpacing: 2,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Container(
//           width: 150,
//           height: 150,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: const Color(0xFF80DEEA), width: 2),
//             color: const Color(0xFF0A1929),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF80DEEA).withOpacity(0.15),
//                 blurRadius: 20,
//                 spreadRadius: 2,
//               ),
//             ],
//           ),
//           child: Stack(
//             children: [
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(14),
//                 child: Image.asset(
//                   'assets/Zodiac/zodiac-$_currentMonthCode.gif',
//                   width: double.infinity,
//                   height: double.infinity,
//                   fit: BoxFit.cover,
//                   filterQuality: FilterQuality.low, // Add this
//                   gaplessPlayback: true, // Add this
//                   errorBuilder: (context, error, stackTrace) {
//                     return const Center(
//                       child: Icon(
//                         Icons.auto_awesome,
//                         color: Colors.white54,
//                         size: 40,
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

class TokensCard extends StatelessWidget {
  const TokensCard({super.key});

  String get _currentMonthCode {
    final month = DateTime.now().month;
    return month.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Token label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFFF59E0B).withOpacity(0.08),
            border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.2)),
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
              const Text(
                'TOKEN: 0',
                style: TextStyle(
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
                // Zodiac image
                Positioned.fill(
                  child: Image.asset(
                    'assets/Zodiac/zodiac-$_currentMonthCode.gif',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: ShaderMask(
                          shaderCallback:
                              (bounds) => const LinearGradient(
                                colors: [Color(0xFF22D3EE), Color(0xFF8B5CF6)],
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
  }
}
