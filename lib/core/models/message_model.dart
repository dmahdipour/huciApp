import 'package:flutter/foundation.dart';

class MessageModel {
  final int id;
  final String sender;
  final String subject;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.sender,
    required this.subject,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int? ?? 0,
      sender: json['from'] as String? ?? 'System',
      subject: json['subject'] as String? ?? '',
      content: json['text'] as String? ?? json['content'] as String? ?? '',
      createdAt: _parseDate(json['date'] as String? ?? ''),
      isRead: _parseIsRead(json),
    );
  }

  static bool _parseIsRead(Map<String, dynamic> json) {
    // Check 'is_readed' field (API returns 0 or 1)
    final isReaded = json['is_readed'];
    if (isReaded != null) {
      if (isReaded is int) return isReaded == 1;
      if (isReaded is bool) return isReaded;
    }

    // Fallback to 'isRead' field
    final isRead = json['isRead'];
    if (isRead is bool) return isRead;

    return false;
  }

  static DateTime _parseDate(String dateString) {
    try {
      // API returns: "14 July 2026"
      final parts = dateString.trim().split(' ');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = _monthNumber(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      debugPrint('Error parsing date: $e');
    }
    return DateTime.now();
  }

  static int _monthNumber(String name) {
    const months = {
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'may': 5,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    return months[name.toLowerCase()] ?? 1;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'from': sender,
    'subject': subject,
    'text': content,
    'date':
        '${createdAt.day} ${_monthNames[createdAt.month]} ${createdAt.year}',
    'is_readed': isRead ? 1 : 0,
  };

  static const _monthNames = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}
