import 'package:flutter/material.dart';

class AppTheme {
  static const fontFamily = 'YekanBakh';

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A1628),
      fontFamily: fontFamily,
    );
  }
}
