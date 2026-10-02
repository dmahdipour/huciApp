import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF020617),
      fontFamily: 'YekanBakh', // Default font
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: 'YekanBakh'),
        bodyMedium: TextStyle(fontFamily: 'YekanBakh'),
        bodySmall: TextStyle(fontFamily: 'YekanBakh'),
        titleLarge: TextStyle(fontFamily: 'YekanBakh'),
        titleMedium: TextStyle(fontFamily: 'YekanBakh'),
        titleSmall: TextStyle(fontFamily: 'YekanBakh'),
        labelLarge: TextStyle(fontFamily: 'YekanBakh'),
        labelMedium: TextStyle(fontFamily: 'YekanBakh'),
        labelSmall: TextStyle(fontFamily: 'YekanBakh'),
      ),
    );
  }
}
