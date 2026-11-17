import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Keep for now if _saveLanguage still uses it, but will remove if not needed
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/utils/tap_sound.dart';

class LanguageSelectorDialog extends StatefulWidget {
  const LanguageSelectorDialog({super.key});

  @override
  State<LanguageSelectorDialog> createState() => _LanguageSelectorDialogState();
}

class _LanguageSelectorDialogState extends State<LanguageSelectorDialog> {
  late AppLanguage _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<LanguageProvider>().currentLanguage;
  }

  Future<void> _saveLanguage(AppLanguage language) async {
    // LanguageProvider will handle saving to SharedPreferences and notifying listeners
    context.read<LanguageProvider>().setLanguage(language);

    setState(() {
      _selectedLanguage = language;
    });

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Dialog(
      backgroundColor: const Color(0xFF0f172a),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: const Color(0xFF334155).withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.language_outlined,
                  color: Color.fromARGB(255, 241, 244, 245),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  localizations.selectLanguage,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildLanguageOption(AppLanguage.en, 'English', '🇬🇧'),
            _buildLanguageOption(AppLanguage.fr, 'Français', '🇫🇷'),
            _buildLanguageOption(AppLanguage.fa, 'فارسی', '🇮🇷'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: TapSound.withSound(() => Navigator.pop(context)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF334155),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                localizations.cancel,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(AppLanguage language, String name, String flag) {
    final isSelected = _selectedLanguage == language;

    return InkWell(
      onTap: TapSound.withSound(() => _saveLanguage(language)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? const Color(0xFF00CED1).withOpacity(0.15)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected
                    ? const Color(0xFF00CED1)
                    : const Color(0xFF334155).withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF00CED1) : Colors.white,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF00CED1),
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
