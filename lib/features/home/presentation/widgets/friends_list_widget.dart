import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/models/friend_model.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class FriendsListWidget extends StatelessWidget {
  final List<FriendModel> friends;

  const FriendsListWidget({super.key, required this.friends});

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.totalReferrals,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        friends.isEmpty
            ? _buildEmptyState(localizations)
            : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: friends.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _buildFriendCard(friends[index]);
              },
            ),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations localizations) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            localizations.noReferrals,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localizations.noReferralsDescription,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendCard(FriendModel friend) {
    final displayName =
        friend.name != '-' && friend.name.isNotEmpty
            ? friend.name
            : friend.userName != '-' && friend.userName.isNotEmpty
            ? friend.userName
            : 'User #${friend.telegramId}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _getMemberTypeColor(friend.memberType).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar Placeholder (Circle with Initial)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  _getMemberTypeColor(friend.memberType).withOpacity(0.3),
                  _getMemberTypeColor(friend.memberType).withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: _getMemberTypeColor(friend.memberType),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                style: TextStyle(
                  color: _getMemberTypeColor(friend.memberType),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _getMemberTypeColor(
                          friend.memberType,
                        ).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getMemberTypeColor(friend.memberType),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        friend.memberType,
                        style: TextStyle(
                          color: _getMemberTypeColor(friend.memberType),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.white54,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      friend.registerDate,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star, size: 14, color: Color(0xFFFFCA28)),
                    const SizedBox(width: 4),
                    Text(
                      friend.score.toString(),
                      style: const TextStyle(
                        color: Color(0xFFFFCA28),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getMemberTypeColor(String memberType) {
    switch (memberType.toLowerCase()) {
      case 'developer':
        return const Color(0xFF22C55E);
      case 'producer':
        return const Color(0xFFA855F7);
      default:
        return const Color(0xFF06B6D4);
    }
  }
}
