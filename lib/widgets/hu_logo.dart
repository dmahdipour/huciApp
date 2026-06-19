import 'package:flutter/material.dart';

class HULogo extends StatelessWidget {
  const HULogo({super.key});

  @override
  Widget build(BuildContext context) {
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
