class UserModel {
  final int id;
  final String email;
  final String userName;
  final String name;
  final String? telegramId;
  final String? avatar;
  final String registerDate;
  final String memberType;
  final int score;
  final int token;
  final int notificationCount;

  UserModel({
    required this.id,
    required this.email,
    required this.userName,
    required this.name,
    this.telegramId,
    this.avatar,
    required this.registerDate,
    required this.memberType,
    required this.score,
    required this.token,
    required this.notificationCount,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      userName: json['user_name'] ?? '',
      name: json['name'] ?? '',
      telegramId: json['telegram_id']?.toString(),
      avatar: json['avatar'],
      registerDate: json['register_date'] ?? '',
      memberType: json['member_type'] ?? 'Public',
      score: json['score'] ?? 0,
      token: json['token'] ?? 0,
      notificationCount: json['notification_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'user_name': userName,
      'name': name,
      'telegram_id': telegramId,
      'avatar': avatar,
      'register_date': registerDate,
      'member_type': memberType,
      'score': score,
      'token': token,
      'notification_count': notificationCount,
    };
  }

  UserModel copyWith({
    int? id,
    String? email,
    String? userName,
    String? name,
    String? telegramId,
    String? avatar,
    String? registerDate,
    String? memberType,
    int? score,
    int? token,
    int? notificationCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      userName: userName ?? this.userName,
      name: name ?? this.name,
      telegramId: telegramId ?? this.telegramId,
      avatar: avatar ?? this.avatar,
      registerDate: registerDate ?? this.registerDate,
      memberType: memberType ?? this.memberType,
      score: score ?? this.score,
      token: token ?? this.token,
      notificationCount: notificationCount ?? this.notificationCount,
    );
  }

  String get displayName {
    if (userName.isNotEmpty && userName != '-') return userName;
    if (name.isNotEmpty && name != '-') return name;
    return email.split('@').first;
  }

  int get daysSinceRegistration {
    try {
      // Parse "10 July 2026"
      final parts = registerDate.split(' ');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = _getMonthNumber(parts[1]);
        final year = int.parse(parts[2]);
        final registrationDateTime = DateTime(year, month, day);
        final now = DateTime.now();
        return now.difference(registrationDateTime).inDays.abs();
      }
    } catch (e) {
      print('Error parsing registration date: $e');
    }
    return 0;
  }

  int _getMonthNumber(String monthName) {
    final months = {
      'January': 1,
      'February': 2,
      'March': 3,
      'April': 4,
      'May': 5,
      'June': 6,
      'July': 7,
      'August': 8,
      'September': 9,
      'October': 10,
      'November': 11,
      'December': 12,
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return months[monthName] ?? 1;
  }
}
