import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HUApp());
}

class HUApp extends StatelessWidget {
  const HUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Humans CIpher",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1B2A),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}
