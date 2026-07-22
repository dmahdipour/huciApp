class UserModel {
  final int id;
  final String email;
  final String userName;
  final String name;
  final String? telegramId;
  final String? avatar;
  final DateTime registerDate;
  final String memberType;
  final int score;
  final int token;
  final int notificationCount;
  final int referralCode;

  const UserModel({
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
    required this.referralCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: json['email'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      telegramId: json['telegram_id']?.toString(),
      avatar: json['avatar'] as String?,
      registerDate: _parseDate(json['register_date'] as String? ?? ''),
      memberType: json['member_type'] as String? ?? 'Public',
      score: (json['score'] as num?)?.toInt() ?? 0,
      token: (json['token'] as num?)?.toInt() ?? 0,
      notificationCount: (json['notification_count'] as num?)?.toInt() ?? 0,
      referralCode: (json['referal_code'] as num?)?.toInt() ?? 0,
    );
  }

  static DateTime _parseDate(String raw) {
    try {
      final parts = raw.trim().split(' ');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          _monthNumber(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return DateTime.now();
  }

  static int _monthNumber(String name) {
    // lowercase keys eliminate the duplicate 'May' bug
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'user_name': userName,
    'name': name,
    'telegram_id': telegramId,
    'avatar': avatar,
    'register_date':
        '${registerDate.day} ${_monthNames[registerDate.month]} ${registerDate.year}',
    'member_type': memberType,
    'score': score,
    'token': token,
    'notification_count': notificationCount,
    'referal_code': referralCode,
  };

  UserModel copyWith({
    int? id,
    String? email,
    String? userName,
    String? name,
    String? telegramId,
    String? avatar,
    DateTime? registerDate,
    String? memberType,
    int? score,
    int? token,
    int? notificationCount,
    int? referralCode,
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
      referralCode: referralCode ?? this.referralCode,
    );
  }

  String get displayName {
    if (userName.isNotEmpty && userName != '-') return userName;
    if (name.isNotEmpty && name != '-') return name;
    return email.split('@').first;
  }

  // No more try/catch, no more .abs() — just clean DateTime arithmetic
  int get daysSinceRegistration =>
      DateTime.now().difference(registerDate).inDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is UserModel && id == other.id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'UserModel(id: $id, userName: $userName, email: $email)';
}
