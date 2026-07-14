import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/message_model.dart';

class MessageCard extends StatelessWidget {
  final MessageModel message;
  final VoidCallback onTap;

  const MessageCard({super.key, required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = !message.isRead;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: (isUnread ? const Color(0xFF1e293b) : const Color(0xFF0f172a))
              .withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isUnread
                    ? const Color(0xFF00CED1).withOpacity(0.5)
                    : const Color(0xFF334155).withOpacity(0.3),
          ),
          boxShadow:
              isUnread
                  ? [
                    BoxShadow(
                      color: const Color(0xFF00CED1).withOpacity(0.1),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                  : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    message.sender,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isUnread)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00CED1),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.content,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 12,
                  color: Colors.white.withOpacity(0.5),
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDate(message.createdAt),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }
}
