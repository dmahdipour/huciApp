import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/features/home/presentation/pages/media_screen.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../pages/chanceflip_game_screen.dart';
import '../pages/stories_screen.dart';
import '../../../../core/utils/tap_sound.dart';

class ActionButtons extends StatelessWidget {
  const ActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(
      context.watch<LanguageProvider>().currentLanguage,
    );
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: localizations.miniGamesLabel,
            icon: Icons.sports_esports_rounded,
            accentColor: const Color(0xFF3B82F6),
            onTap: TapSound.withRequiredSound(() {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChanceflipGameScreen(),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            label: localizations.mediaLabel,
            icon: Icons.play_circle_outline_rounded,
            accentColor: const Color(0xFF8B5CF6),
            onTap: TapSound.withRequiredSound(() {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MediaScreen()),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: TapSound.withSound(onTap),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF131B2E).withOpacity(0.7),
          border: Border.all(color: accentColor.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accentColor.withOpacity(0.8), size: 18),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFFCBD5E1),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
