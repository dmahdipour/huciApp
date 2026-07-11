// import 'package:flutter/material.dart';

// class HULogo extends StatelessWidget {
//   final double? height;
//   final double? width;

//   const HULogo({super.key, this.height, this.width});

//   @override
//   Widget build(BuildContext context) {
//     return Image.asset(
//       'assets/logo.png',
//       height: height ?? 120,
//       width: width ?? 120,
//       fit: BoxFit.contain,
//       errorBuilder: (context, error, stackTrace) {
//         // Fallback to text logo if image fails to load
//         return _buildTextLogo();
//       },
//     );
//   }

//   Widget _buildTextLogo() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'H',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 42,
//             fontWeight: FontWeight.w900,
//             letterSpacing: -1,
//           ),
//         ),
//         Transform.translate(
//           offset: const Offset(-4, 0),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
//             decoration: BoxDecoration(
//               color: const Color(0xFF80DEEA),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: const Text(
//               'U',
//               style: TextStyle(
//                 color: Color(0xFF006064),
//                 fontSize: 36,
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//           ),
//         ),
//         Transform.translate(
//           offset: const Offset(-4, -2),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFAB91),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: const Text(
//               'a',
//               style: TextStyle(
//                 color: Color(0xFFBF360C),
//                 fontSize: 36,
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

class HULogo extends StatelessWidget {
  final double? height;
  final double? width;

  const HULogo({super.key, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.08),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Image.asset(
        'assets/logo.png',
        height: height ?? 110,
        width: width ?? 110,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildTextLogo(),
      ),
    );
  }

  Widget _buildTextLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'H',
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
          ),
        ),
        Transform.translate(
          offset: const Offset(-3, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Text(
              'U',
              style: TextStyle(
                color: Color(0xFF042F2E),
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(-3, -2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFB923C), Color(0xFFF97316)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Text(
              'a',
              style: TextStyle(
                color: Color(0xFF431407),
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
