import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../auth/presentation/pages/auth_screen.dart';
import '../pages/edit_profile_screen.dart';
import '../pages/settings_screen.dart';
import 'language_selector_dialog.dart';

class ProfileBottomSheet extends StatelessWidget {
  const ProfileBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileBottomSheet(),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    Navigator.pop(context); // Close profile sheet
    Future.delayed(const Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => const LanguageSelectorDialog(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF0f172a),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border(top: BorderSide(color: Color(0xFF334155), width: 1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ PASS CONTEXT HERE
              _buildAvatar(context, userProvider),
              const SizedBox(height: 16),
              _buildUsername(userProvider),
              const SizedBox(height: 4),
              _buildMemberBadge(userProvider),
              const SizedBox(height: 8),
              _buildJoinDate(userProvider, localizations),
              const SizedBox(height: 24),
              _buildSheetItem(
                context,
                Icons.person_outline,
                localizations.editProfile,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                },
              ),
              _buildSheetItem(
                context,
                Icons.settings_outlined,
                localizations.settings,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              const Divider(color: Color(0xFF334155), height: 32),
              _buildSheetItem(
                context,
                Icons.logout,
                localizations.logout,
                isLogout: true,
                userProvider: userProvider,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatar(BuildContext context, UserProvider userProvider) {
    final currentAvatar = userProvider.currentUser?.avatar;
    final displayName = userProvider.displayName;

    String avatarUrl = '';
    if (currentAvatar != null &&
        currentAvatar != '-' &&
        currentAvatar.isNotEmpty) {
      if (currentAvatar.startsWith('http')) {
        avatarUrl = currentAvatar;
      } else {
        avatarUrl = 'https://testapi.chanceflip.com/$currentAvatar';
      }
    }

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EditProfileScreen()),
        );
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
        ),
        child:
            avatarUrl.isNotEmpty
                ? ClipOval(
                  child: Image.network(
                    avatarUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value:
                              loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withOpacity(0.5),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('  Failed to load avatar: $avatarUrl');
                      debugPrint('Error: $error');
                      return Center(
                        child: Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                )
                : Center(
                  child: Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildUsername(UserProvider userProvider) {
    return Text(
      userProvider.displayName,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMemberBadge(UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _getMemberTypeColor(userProvider.memberType).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getMemberTypeColor(userProvider.memberType)),
      ),
      child: Text(
        userProvider.memberType,
        style: TextStyle(
          color: _getMemberTypeColor(userProvider.memberType),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildJoinDate(
    UserProvider userProvider,
    AppLocalizations localizations,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.calendar_today, size: 12, color: Colors.white60),
        const SizedBox(width: 4),
        Text(
          localizations.memberSinceDate(userProvider.registerDateTime),
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }

  Color _getMemberTypeColor(String memberType) {
    switch (memberType.toLowerCase()) {
      case 'public':
        return const Color(0xFF00CED1);
      case 'developer':
        return const Color(0xFFFF7043);
      case 'producer':
        return const Color(0xFFFFCA28);
      default:
        return const Color(0xFF00CED1);
    }
  }

  Widget _buildSheetItem(
    BuildContext context,
    IconData icon,
    String title, {
    bool isLogout = false,
    UserProvider? userProvider,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap:
          onTap ??
          () {
            Navigator.pop(context);
            if (isLogout && userProvider != null) {
              _logout(context, userProvider);
            }
          },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isLogout ? Colors.redAccent : Colors.white70,
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isLogout ? Colors.redAccent : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, UserProvider userProvider) async {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0f172a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(Icons.logout, color: Colors.redAccent),
                const SizedBox(width: 12),
                Text(
                  localizations.logout,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            content: Text(
              localizations.logoutConfirm,
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  localizations.cancel,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  localizations.logout,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (shouldLogout == true) {
      await userProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
          (route) => false,
        );
      }
    }
  }
}
