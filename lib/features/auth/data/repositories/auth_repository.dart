class AuthRepository {
  static const _demoUsername = 'demo';
  static const _demoPassword = '123456';
  static const _demoEmail = 'demo@example.com';

  Future<void> login(String usernameOrEmail, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final input = usernameOrEmail.trim().toLowerCase();
    final isUsername = input == _demoUsername;
    final isEmail = input == _demoEmail;

    if ((isUsername || isEmail) && password == _demoPassword) {
      return;
    }
    throw Exception('Invalid credentials. Use demo / 123456');
  }

  Future<void> signup({
    required String username,
    required String email,
    required String password,
    String? referralCode,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (username.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw Exception('All fields are required');
    }
  }
}
