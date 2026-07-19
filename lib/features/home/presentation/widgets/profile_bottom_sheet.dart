import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../auth/presentation/pages/auth_screen.dart';

class ProfileBottomSheet extends StatelessWidget {
  const ProfileBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              _buildAvatar(userProvider),
              const SizedBox(height: 16),
              _buildUsername(userProvider),
              const SizedBox(height: 4),
              _buildMemberBadge(userProvider),
              const SizedBox(height: 8),
              _buildJoinDate(userProvider),
              const SizedBox(height: 24),
              _buildSheetItem(context, Icons.person_outline, 'Edit Profile'),
              _buildSheetItem(context, Icons.settings_outlined, 'Settings'),
              const Divider(color: Color(0xFF334155), height: 32),
              _buildSheetItem(
                context,
                Icons.logout,
                'Logout',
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

  Widget _buildAvatar(UserProvider userProvider) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
      ),
      child: Center(
        child: Text(
          userProvider.displayName.isNotEmpty
              ? userProvider.displayName[0].toUpperCase()
              : 'U',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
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

  // Widget _buildJoinDate(UserProvider userProvider) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.center,
  //     children: [
  //       const Icon(Icons.calendar_today, size: 12, color: Colors.white60),
  //       const SizedBox(width: 4),
  //       Text(
  //         'Joined ${userProvider.daysSinceRegistration} days ago',
  //         style: const TextStyle(color: Colors.white60, fontSize: 12),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildJoinDate(UserProvider userProvider) {
    final registerDate = userProvider.registerDateTime;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.calendar_today, size: 12, color: Colors.white60),
        const SizedBox(width: 4),
        Text(
          registerDate != null
              ? 'Joined ${_formatDate(registerDate)}'
              : 'Recently joined',
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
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
  }) {
    return InkWell(
      onTap: () {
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
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0f172a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.logout, color: Colors.redAccent),
                SizedBox(width: 12),
                Text('Logout', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: const Text(
              'Are you sure you want to logout?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white70),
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
                child: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.white),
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
