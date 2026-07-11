// import 'package:flutter/material.dart';

// class HumansCipherBanner extends StatelessWidget {
//   const HumansCipherBanner({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(width: 2, color: Colors.transparent),
//         gradient: const LinearGradient(
//           colors: [Color(0xFF1A1040), Color(0xFF2D1B69), Color(0xFF1A1040)],
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF7C4DFF).withOpacity(0.3),
//             blurRadius: 15,
//             spreadRadius: 1,
//           ),
//         ],
//       ),
//       child: Container(
//         padding: const EdgeInsets.all(2),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           gradient: const LinearGradient(
//             colors: [Color(0xFF2979FF), Color(0xFF7C4DFF), Color(0xFFE040FB)],
//           ),
//         ),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             color: const Color(0xFF1A1040),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 'HU',
//                 style: TextStyle(
//                   color: Color(0xFFFFD54F),
//                   fontSize: 22,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//               const Text(
//                 'mans ',
//                 style: TextStyle(
//                   color: Colors.white70,
//                   fontSize: 20,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//               const Text(
//                 'CI',
//                 style: TextStyle(
//                   color: Color(0xFFFFD54F),
//                   fontSize: 22,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//               const Text(
//                 'pher',
//                 style: TextStyle(
//                   color: Colors.white70,
//                   fontSize: 20,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class HumansCipherBanner extends StatelessWidget {
  const HumansCipherBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFDB2777)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1.5),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.5),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0A26), Color(0xFF130D30)],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback:
                  (bounds) => const LinearGradient(
                    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                  ).createShader(bounds),
              child: const Text(
                'HU',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const Text(
              'mans',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 18,
                fontWeight: FontWeight.w300,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 6),
            ShaderMask(
              shaderCallback:
                  (bounds) => const LinearGradient(
                    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                  ).createShader(bounds),
              child: const Text(
                'CI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const Text(
              'pher',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 18,
                fontWeight: FontWeight.w300,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
