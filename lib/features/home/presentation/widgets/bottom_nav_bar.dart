import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/tap_sound.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTapped;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(
      context.watch<LanguageProvider>().currentLanguage,
    );
    final items = [
      _NavDef(Icons.home_rounded, localizations.navHome),
      _NavDef(Icons.school_rounded, localizations.navPrinciples),
      _NavDef(Icons.people_rounded, localizations.navFriends),
      _NavDef(Icons.trending_up_rounded, localizations.navIncomes),
      // _NavDef(Icons.menu_book_rounded, localizations.navGuide),
      _NavDef(Icons.info_outline_rounded, localizations.navInfo),
    ];

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0C1220).withOpacity(0.85),
            border: const Border(
              top: BorderSide(color: Color(0xFF1E293B), width: 0.5),
            ),
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final isSelected = selectedIndex == i;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: TapSound.withSound(() => onTapped(i)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Active indicator line
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        height: 2,
                        width: isSelected ? 20 : 0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(1),
                          color: const Color(0xFF3B82F6),
                          boxShadow:
                              isSelected
                                  ? [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF3B82F6,
                                      ).withOpacity(0.5),
                                      blurRadius: 6,
                                    ),
                                  ]
                                  : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(fontSize: isSelected ? 1 : 0),
                        child: Icon(
                          item.icon,
                          color:
                              isSelected
                                  ? const Color(0xFF3B82F6)
                                  : const Color(0xFF475569),
                          size: isSelected ? 23 : 22,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          color:
                              isSelected
                                  ? const Color(0xFF93C5FD)
                                  : const Color(0xFF475569),
                          fontSize: 10,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavDef {
  final IconData icon;
  final String label;
  const _NavDef(this.icon, this.label);
}
