import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/message_model.dart';
import '../../../../core/utils/tap_sound.dart';

class MessageCard extends StatelessWidget {
  final MessageModel message;
  final VoidCallback onTap;

  const MessageCard({super.key, required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = !message.isRead;

    return GestureDetector(
      onTap: TapSound.withSound(onTap),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: (isUnread ? const Color(0xFF1e293b) : const Color(0xFF0f172a))
              .withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isUnread
                    ? const Color(0xFF00CED1).withOpacity(0.5)
                    : const Color(0xFF334155).withOpacity(0.3),
            width: isUnread ? 1.5 : 1,
          ),
          boxShadow:
              isUnread
                  ? [
                    BoxShadow(
                      color: const Color(0xFF00CED1).withOpacity(0.15),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                  : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Sender Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient:
                        isUnread
                            ? const LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                            )
                            : const LinearGradient(
                              colors: [Color(0xFF64748B), Color(0xFF475569)],
                            ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow:
                        isUnread
                            ? [
                              BoxShadow(
                                color: const Color(0xFF3B82F6).withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                            : null,
                  ),
                  child: Center(
                    child: Text(
                      message.sender.isNotEmpty
                          ? message.sender[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              message.subject.isNotEmpty
                                  ? message.subject
                                  : message.sender,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight:
                                    isUnread
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF00CED1),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFF00CED1),
                                    blurRadius: 6,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(message.createdAt),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Message Preview
            Text(
              message.content,
              style: TextStyle(
                color:
                    isUnread
                        ? Colors.white.withOpacity(0.9)
                        : Colors.white.withOpacity(0.6),
                fontSize: 14,
                height: 1.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }
}
