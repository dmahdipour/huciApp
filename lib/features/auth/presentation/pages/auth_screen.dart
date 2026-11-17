import 'package:flutter/material.dart';
import '../widgets/login_form.dart';
import '../widgets/signup_form.dart';
import '../../../../features/home/presentation/widgets/hu_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/utils/tap_sound.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(currentLanguage);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1628), Color(0xFF0D1B2A), Color(0xFF1A1040)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar with Language Selector
              // Padding(
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: 20,
              //     vertical: 10,
              //   ),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.end,
              //     children: [
              //       _LanguageSelector(),
              //     ],
              //   ),
              // ),
              const SizedBox(height: 20),

              const HULogo(height: 120, width: 120),
              const SizedBox(height: 8),

              // Welcoming Text (Localized)
              Text(
                isLogin ? loc.welcomeBack : loc.joinCipher,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isLogin ? loc.loginContinue : loc.createAccount,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 30),

              // Toggle Switch (Login / Signup) - Localized
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF162236),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2A3A50)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleButton(
                      loc.login,
                      isLogin,
                      () => setState(() => isLogin = true),
                    ),
                    _buildToggleButton(
                      loc.signup,
                      !isLogin,
                      () => setState(() => isLogin = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Forms Area
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    0,
                    24,
                    MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: isLogin ? LoginForm() : SignupForm(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String title, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: TapSound.withSound(onTap),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2979FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white54,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// Language Selector Widget
class _LanguageSelector extends StatefulWidget {
  const _LanguageSelector();

  @override
  State<_LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<_LanguageSelector> {
  bool _expanded = false;

  static const _flags = {
    AppLanguage.en: '🇺🇸',
    AppLanguage.fr: '🇫🇷',
    AppLanguage.fa: '🇮🇷',
  };

  void _handleTap(AppLanguage lang) {
    if (!_expanded) {
      setState(() => _expanded = true);
      return;
    }
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    if (lang != currentLanguage) {
      context.read<LanguageProvider>().setLanguage(lang);
    }
    setState(() => _expanded = false);
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final otherLanguages =
        _flags.keys.where((l) => l != currentLanguage).toList();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFlagButton(currentLanguage, _flags[currentLanguage]!),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child:
                _expanded
                    ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final lang in otherLanguages) ...[
                          const SizedBox(width: 4),
                          _buildFlagButton(lang, _flags[lang]!),
                        ],
                      ],
                    )
                    : const SizedBox(width: 0, height: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildFlagButton(AppLanguage lang, String flagEmoji) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final isActive = currentLanguage == lang;
    return GestureDetector(
      onTap: TapSound.withSound(() => _handleTap(lang)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
          border: Border.all(
            color: isActive ? const Color(0xFF00CED1) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: const Color(0xFF00CED1).withOpacity(0.3),
                      blurRadius: 6,
                    ),
                  ]
                  : null,
        ),
        child: Center(
          child: Text(flagEmoji, style: const TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
}
