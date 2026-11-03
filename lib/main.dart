import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/user_provider.dart';
import 'core/providers/language_provider.dart';
import 'features/auth/presentation/pages/auth_screen.dart';
import 'features/home/presentation/pages/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/user_provider.dart';
import 'core/providers/language_provider.dart';
import 'core/utils/version_checker.dart';
import 'core/localization/app_language.dart';

import 'core/providers/music_provider.dart';
import 'core/utils/route_observer.dart';
import 'core/utils/tap_sound.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TapSound.initialize();

  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MusicProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'HUCI',
          debugShowCheckedModeBanner: false,
          navigatorObservers: [routeObserver],
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF0A1628),
          ),
          builder: (context, child) {
            final lang = context.watch<LanguageProvider>().currentLanguage;
            return Directionality(
              textDirection:
                  lang == AppLanguage.fa
                      ? TextDirection.rtl
                      : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const AuthWrapper(),
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Load user data after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    final userProvider = context.read<UserProvider>();
    await userProvider.loadUserFromPrefs();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        // Show loading screen while initializing
        if (!userProvider.isInitialized) {
          return Scaffold(
            backgroundColor: const Color(0xFF0A1628),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF00CED1)),
                  const SizedBox(height: 20),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return userProvider.isLoggedIn
            ? const HomeScreen()
            : const AuthScreen();
      },
    );
  }
}
