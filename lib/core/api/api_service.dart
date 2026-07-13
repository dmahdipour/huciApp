import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Base URL - Change this when moving to production
  static const String _baseUrl = 'https://testapi.chanceflip.com';
  static const String _apiVersion = '/api/v2';

  // Common headers
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ─────────────────────────────────────────────────────────────
  // Generic HTTP Methods
  // ─────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl$_apiVersion$endpoint'),
        headers: _headers,
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      print('🔍 API Response ($endpoint): $data');

      // Extract status_code (can be string or int)
      final apiStatusCode = data['status_code']?.toString();
      final bool isHttpSuccess =
          response.statusCode == 200 || response.statusCode == 201;

      // Check if API returned success (200, 201, etc.)
      final bool isApiSuccess =
          apiStatusCode == '200' ||
          apiStatusCode == '201' ||
          data['success'] == true;

      // Extract error message
      String errorMessage = data['message'] ?? data['error'] ?? 'Unknown error';

      return {
        'success': isHttpSuccess && isApiSuccess,
        'statusCode': response.statusCode,
        'apiStatusCode': apiStatusCode,
        'data': data,
        'message': errorMessage,
        'error': errorMessage,
      };
    } catch (e) {
      print('❌ Network error in _post: $e');
      return {
        'success': false,
        'statusCode': 0,
        'apiStatusCode': null,
        'data': null,
        'message': 'Network error: ${e.toString()}',
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  static Future<Map<String, dynamic>> _get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$_apiVersion$endpoint'),
        headers: _headers,
      );

      final data = jsonDecode(response.body);

      print('🔍 API GET Response ($endpoint): $data');

      final apiStatusCode = data['status_code']?.toString();
      final bool isHttpSuccess = response.statusCode == 200;
      final bool isApiSuccess =
          apiStatusCode == '200' || apiStatusCode == '201';

      String errorMessage = data['message'] ?? data['error'] ?? 'Unknown error';

      return {
        'success': isHttpSuccess && isApiSuccess,
        'statusCode': response.statusCode,
        'apiStatusCode': apiStatusCode,
        'data': data['data'],
        'message': errorMessage,
      };
    } catch (e) {
      print('❌ Network error in _get: $e');
      return {
        'success': false,
        'statusCode': 0,
        'apiStatusCode': null,
        'data': null,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // ─────────────────────────────────────────────────────────────
  // AUTHENTICATION APIs
  // ─────────────────────────────────────────────────────────────

  /// Signup new user
  /// POST /api/v2/member/signup
  /// Required: username, email, password
  /// Optional: referee
  static Future<Map<String, dynamic>> signup({
    required String username,
    required String email,
    required String password,
    String? referee,
  }) {
    final body = {'user_name': username, 'email': email, 'password': password};

    if (referee != null && referee.isNotEmpty) {
      body['referee'] = referee;
    }

    return _post('/member/signup', body);
  }

  /// Confirm email with verification code
  /// POST /api/v2/member/confirm_email
  /// Required: email, confirm_code
  static Future<Map<String, dynamic>> confirmEmail({
    required String email,
    required String confirmCode,
  }) {
    return _post('/member/confirm_email', {
      'email': email,
      'confirm_code': confirmCode,
    });
  }

  /// Resend email confirmation code
  /// POST /api/v2/member/resend_confirm_email
  /// Required: email
  static Future<Map<String, dynamic>> resendConfirmEmail({
    required String email,
  }) {
    return _post('/member/resend_confirm_email', {'email': email});
  }

  /// Request password reset code
  /// POST /api/v2/member/forget_password
  /// Required: email
  static Future<Map<String, dynamic>> forgetPassword({required String email}) {
    return _post('/member/forget_password', {'email': email});
  }

  /// Change password with verification code
  /// POST /api/v2/member/change_password
  /// Required: email, password (new), confirm_code
  static Future<Map<String, dynamic>> changePassword({
    required String email,
    required String newPassword,
    required String confirmCode,
  }) {
    return _post('/member/change_password', {
      'email': email,
      'password': newPassword,
      'confirm_code': confirmCode,
    });
  }

  /// Login user
  /// POST /api/v2/member/login
  /// Required: user_name or email, password
  /// Note: You should declare if it's email or username
  static Future<Map<String, dynamic>> login({
    String? username,
    String? email,
    required String password,
  }) {
    final body = <String, dynamic>{'password': password};

    // Determine if login is by username or email
    if (username != null && username.isNotEmpty) {
      body['user_name'] = username;
      body['login_type'] = 'username';
    } else if (email != null && email.isNotEmpty) {
      body['email'] = email;
      body['login_type'] = 'email';
    }

    return _post('/member/login', body);
  }

  // ─────────────────────────────────────────────────────────────
  // USER DATA APIs
  // ─────────────────────────────────────────────────────────────

  /// Get user's referrals/friends list
  /// POST /api/v2/member/referals
  /// Required: id (user id)
  static Future<Map<String, dynamic>> getReferrals({required String userId}) {
    return _post('/member/referals', {'id': userId});
  }

  /// Get user's scores
  /// POST /api/v2/member/get_score
  /// Required: id (user id)
  static Future<Map<String, dynamic>> getScore({required String userId}) {
    return _post('/member/get_score', {'id': userId});
  }
}
