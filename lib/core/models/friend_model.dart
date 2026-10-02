class FriendModel {
  final String email;
  final String userName;
  final String telegramId;
  final String name;
  final String? avatar;
  final String registerDate;
  final String memberType;
  final int score;
  final int token;
  final int notificationCount;
  final int referralCode;

  FriendModel({
    required this.email,
    required this.userName,
    required this.telegramId,
    required this.name,
    this.avatar,
    required this.registerDate,
    required this.memberType,
    required this.score,
    required this.token,
    required this.notificationCount,
    required this.referralCode,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) {
    return FriendModel(
      email: json['email'] as String? ?? '-',
      userName: json['user_name'] as String? ?? '-',
      telegramId: json['telegram_id']?.toString() ?? '',
      name: json['name'] as String? ?? '-',
      avatar: json['avatar'] as String?,
      registerDate: json['register_date'] as String? ?? '',
      memberType: json['member_type'] as String? ?? 'Public',
      score: (json['score'] as num?)?.toInt() ?? 0,
      token: (json['token'] as num?)?.toInt() ?? 0,
      notificationCount: (json['notification_count'] as num?)?.toInt() ?? 0,
      referralCode: (json['referal_code'] as num?)?.toInt() ?? 0,
    );
  }
}
