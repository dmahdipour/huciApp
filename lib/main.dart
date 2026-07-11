import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/auth/presentation/pages/auth_screen.dart'; // Adjust path if needed
import 'features/home/presentation/pages/home_screen.dart'; // Adjust path if needed

void main() async {
  // Required before calling any async functions in main()
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HUCI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(), // Or your custom theme
      home: const AuthWrapper(), // This checks if the user is logged in
    );
  }
}

// This widget decides which screen to show first
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    // Check the flag we saved during login/signup
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    setState(() {
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // Optional: Create a nice Splash Screen here later
      return Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00CED1)),
        ),
      );
    }

    // If logged in, go to Home. If not, go to Auth.
    return _isLoggedIn ? const HomeScreen() : const AuthScreen();
  }
}
