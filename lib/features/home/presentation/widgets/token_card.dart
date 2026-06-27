import 'package:flutter/material.dart';

class TokenCard extends StatelessWidget {
  const TokenCard({super.key});

  // Get current month as two-digit string
  String get _currentMonthCode {
    final month = DateTime.now().month;
    return month.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'TOKEN: 0',
          style: TextStyle(
            color: Color.fromARGB(255, 238, 184, 6),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF80DEEA), width: 2),
            color: const Color(0xFF0A1929),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF80DEEA).withOpacity(0.15),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/Zodiac/zodiac-$_currentMonthCode.gif',
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low, // Add this
                  gaplessPlayback: true, // Add this
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.auto_awesome,
                        color: Colors.white54,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
