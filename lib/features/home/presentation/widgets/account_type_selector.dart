import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../pages/membership_page.dart';
import '../../../../core/models/membership_type.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/tap_sound.dart';

class AccountTypeSelector extends StatelessWidget {
  /// Server value of the user's role (Persian strings, e.g. 'عمومی').
  final String selectedType;
  final ValueChanged<String> onSelected;

  const AccountTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  static const _surface = Color(0xFF0F172A);
  static const _border = Color(0x1AFFFFFF); // ~10% white

  // `id` stays the Persian server value; `labels` is what the user sees.
  static const _types = [
    _AccType(
      id: 'عمومی',
      color: Color(0xFF06B6D4),
      icon: Icons.public_rounded,
      aliases: ['public', 'general', 'normal', 'user'],
      labels: {
        AppLanguage.fa: 'عمومی',
        AppLanguage.en: 'Public',
        AppLanguage.fr: 'Public',
      },
    ),
    _AccType(
      id: 'توسعه‌دهنده',
      color: Color(0xFF22C55E),
      icon: Icons.code_rounded,
      membership: MembershipType.developer,
      aliases: ['developer', 'dev', 'توسعه دهنده'],
      labels: {
        AppLanguage.fa: 'توسعه‌دهنده',
        AppLanguage.en: 'Developer',
        AppLanguage.fr: 'Développeur',
      },
    ),
    _AccType(
      id: 'تهیه‌کننده',
      color: Color(0xFFA855F7),
      icon: Icons.auto_awesome_rounded,
      membership: MembershipType.producer,
      aliases: ['producer', 'provider', 'تهیه کننده'],
      labels: {
        AppLanguage.fa: 'تهیه‌کننده',
        AppLanguage.en: 'Producer',
        AppLanguage.fr: 'Producteur',
      },
    ),
  ];

  void _handleTap(
    BuildContext context,
    _AccType type,
    AppLanguage lang,
    bool isCurrent,
  ) {
    HapticFeedback.selectionClick();
    final loc = AppLocalizations(lang);

    // Tapping the role you already have
    if (isCurrent) {
      if (type.membership == null) {
        onSelected(type.id); // Public: accept silently
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(loc.alreadyMember(type.label(lang))),
            backgroundColor: const Color(0xFF1E293B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: type.color.withValues(alpha: 0.5)),
            ),
          ),
        );
      return;
    }

    // Developer / Producer → request page
    final membership = type.membership;
    if (membership != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MembershipPage(membershipType: membership),
        ),
      );
    } else {
      onSelected(type.id);
    }
  }

  /// Makes Persian/English role strings comparable:
  /// Arabic ي/ك → Persian ی/ک, drops half-spaces/spaces/tatweel, lowercases.
  static String _norm(String s) =>
      s
          .replaceAll('ي', 'ی') // ي → ی
          .replaceAll('ى', 'ی') // ى → ی
          .replaceAll('ك', 'ک') // ك → ک
          .replaceAll(RegExp(r'[‌‍ـ\s_\-]'), '')
          .toLowerCase();

  static bool _matches(_AccType type, String value) {
    final v = _norm(value);
    if (v.isEmpty) return false;
    return _norm(type.id) == v ||
        type.aliases.any((a) => _norm(a) == v) ||
        type.labels.values.any((l) => _norm(l) == v);
  }

  /// Index of the user's role. Unknown/empty values fall back to Public.
  int _selectedIndex() {
    final i = _types.indexWhere((t) => _matches(t, selectedType));
    if (i == -1) {
      debugPrint('⚠️ AccountTypeSelector: unknown memberType "$selectedType"');
      return 0;
    }
    return i;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().currentLanguage;
    final selectedIndex = _selectedIndex();

    // No outer frame — avoids the "box inside a box" look.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (int i = 0; i < _types.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _Segment(
                type: _types[i],
                label: _types[i].label(lang),
                selected: i == selectedIndex,
                onTap: TapSound.withRequiredSound(
                  () =>
                      _handleTap(context, _types[i], lang, i == selectedIndex),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final _AccType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Neutral boxes for all roles; colour lives in the icon.
    // Only the current role gets its colour on the box.
    final radius = BorderRadius.circular(12);
    final textColor = selected ? Colors.white : const Color(0xB3FFFFFF);
    final iconColor = selected ? type.color : type.color.withValues(alpha: 0.8);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color:
            selected
                ? type.color.withValues(alpha: 0.14)
                : AccountTypeSelector._surface.withValues(alpha: 0.85),
        borderRadius: radius,
        border: Border.all(
          color:
              selected
                  ? type.color.withValues(alpha: 0.6)
                  : AccountTypeSelector._border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: TapSound.withSound(onTap),
          borderRadius: radius,
          splashColor: type.color.withValues(alpha: 0.14),
          highlightColor: type.color.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            // Long French labels shrink instead of overflowing
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: iconColor),
                    duration: const Duration(milliseconds: 220),
                    builder: (_, c, __) => Icon(type.icon, size: 16, color: c),
                  ),
                  const SizedBox(width: 7),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: TextStyle(
                      color: textColor,
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    child: Text(label, maxLines: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccType {
  final String id;
  final Color color;
  final IconData icon;
  final MembershipType? membership;
  final Map<AppLanguage, String> labels;

  /// Other values the server might send for this role.
  final List<String> aliases;

  const _AccType({
    required this.id,
    required this.color,
    required this.icon,
    required this.labels,
    this.membership,
    this.aliases = const [],
  });

  String label(AppLanguage lang) => labels[lang] ?? id;
}
