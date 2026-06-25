import 'package:flutter/material.dart';

class HULogo extends StatelessWidget {
  final double? height;
  final double? width;

  const HULogo({super.key, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      height: height ?? 120,
      width: width ?? 120,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to text logo if image fails to load
        return _buildTextLogo();
      },
    );
  }

  Widget _buildTextLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'H',
          style: TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        Transform.translate(
          offset: const Offset(-4, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF80DEEA),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'U',
              style: TextStyle(
                color: Color(0xFF006064),
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(-4, -2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFFAB91),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'a',
              style: TextStyle(
                color: Color(0xFFBF360C),
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
