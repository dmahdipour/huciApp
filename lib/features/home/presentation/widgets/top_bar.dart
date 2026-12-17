import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'profile_bottom_sheet.dart';
import 'top_bar_icon_button.dart';
import 'language_selector_dialog.dart';
import '../pages/message_screen.dart';
import '../pages/leaderboard_screen.dart'; // 💡 NEW: leaderboard entry
import '../../../../core/utils/tap_sound.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  void _showLanguageSelector(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => LanguageSelectorDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final displayName = userProvider.displayName;
        final registerDate = userProvider.registerDateTime;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0f172a).withOpacity(0.80),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF334155).withOpacity(0.45),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: TapSound.withSound(
                        () => ProfileBottomSheet.show(context),
                      ),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: ClipOval(child: _buildAvatar(userProvider)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: Color(0xFFF1F5F9),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF34D399),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF34D399,
                                      ).withOpacity(0.4),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                registerDate != null
                                    ? _formatDate(context, registerDate)
                                    : '',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    // 💡 NEW: Leaderboard (rankings) button
                    Tooltip(
                      message: localizations.leaderboardTitle,
                      child: TopBarIconButton(
                        icon: Icons.emoji_events_rounded,
                        badgeCount: 0, // required param; no badge for rankings
                        onTap: TapSound.withRequiredSound(() {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LeaderboardScreen(),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TopBarIconButton(
                      icon: Icons.mail_rounded,
                      badgeCount: userProvider.notificationCount,
                      onTap: TapSound.withRequiredSound(() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MessagesScreen(),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    return localizations.memberSinceDate(date);
  }

  Widget _buildAvatar(UserProvider userProvider) {
    final avatarUrl = userProvider.avatarUrl;
    final displayName = userProvider.displayName;

    if (avatarUrl != null) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.white.withOpacity(0.1),
            child: Center(
              child: SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(0.5),
                  ),
                  value:
                      loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildInitials(displayName);
        },
      );
    }

    return _buildInitials(displayName);
  }

  Widget _buildInitials(String displayName) {
    return Center(
      child: Text(
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
