import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_response.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const String _baseUrl = 'https://testapi.chanceflip.com';
  static const String _apiVersion = '/api/v2';
  static const Duration _timeout = Duration(seconds: 15);

  String? _authToken;

  void setAuthToken(String token) => _authToken = token;
  void clearAuthToken() => _authToken = null;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // ─────────────────────────────────────────────────────────────
  // Generic HTTP core
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> _request({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    bool unwrapDataField = false,
  }) async {
    final uri = Uri.parse('$_baseUrl$_apiVersion$endpoint');
    try {
      final http.Response raw;
      if (method == 'GET') {
        raw = await http.get(uri, headers: _headers).timeout(_timeout);
      } else {
        raw = await http
            .post(uri, headers: _headers, body: jsonEncode(body ?? {}))
            .timeout(_timeout);
      }

      final Map<String, dynamic> decoded =
          jsonDecode(raw.body) as Map<String, dynamic>;
      debugPrint('🔍 API $method ($endpoint): $decoded');

      final bool isSuccess = raw.statusCode == 200 || raw.statusCode == 201;
      final String message =
          decoded['message'] as String? ??
          decoded['error'] as String? ??
          'Unknown error';
      final dynamic responseData = unwrapDataField ? decoded['data'] : decoded;

      return ApiResponse(
        success: isSuccess,
        statusCode: raw.statusCode,
        data: responseData is Map<String, dynamic> ? responseData : null,
        message: message,
      );
    } on TimeoutException {
      debugPrint('⏱ Timeout: $method $endpoint');
      return const ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Request timed out. Please try again.',
      );
    } catch (e) {
      debugPrint('❌ Network error: $method $endpoint — $e');
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Network error: $e',
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) => _request(method: 'POST', endpoint: endpoint, body: body);

  Future<ApiResponse<Map<String, dynamic>>> _get(String endpoint) =>
      _request(method: 'GET', endpoint: endpoint, unwrapDataField: true);

  // ─────────────────────────────────────────────────────────────
  // AUTHENTICATION APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> signup({
    required String username,
    required String email,
    required String password,
    String? referee,
  }) {
    return post('/member/signup', {
      'user_name': username,
      'email': email,
      'password': password,
      if (referee != null && referee.isNotEmpty) 'referee': referee,
    });
  }

  Future<ApiResponse<Map<String, dynamic>>> confirmEmail({
    required String email,
    required String confirmCode,
  }) {
    return post('/member/confirm_email', {
      'email': email,
      'confirm_code': confirmCode,
    });
  }

  Future<ApiResponse<Map<String, dynamic>>> resendConfirmEmail({
    required String email,
  }) {
    return post('/member/resend_confirm_email', {'email': email});
  }

  Future<ApiResponse<Map<String, dynamic>>> forgetPassword({
    required String email,
  }) {
    return post('/member/forget_password', {'email': email});
  }

  Future<ApiResponse<Map<String, dynamic>>> changePassword({
    required String email,
    required String newPassword,
    required String confirmCode,
  }) {
    return post('/member/change_password', {
      'email': email,
      'password': newPassword,
      'confirm_code': confirmCode,
    });
  }

  Future<ApiResponse<Map<String, dynamic>>> login({
    String? username,
    String? email,
    required String password,
  }) {
    final body = <String, dynamic>{'password': password};
    if (username != null && username.isNotEmpty) {
      body['user_name'] = username;
      body['login_type'] = 'username';
    } else if (email != null && email.isNotEmpty) {
      body['email'] = email;
      body['login_type'] = 'email';
    }
    return post('/member/login', body);
  }

  // ─────────────────────────────────────────────────────────────
  // USER DATA APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> getReferrals({
    required String userId,
  }) {
    return post('/member/referals', {'id': userId});
  }

  Future<ApiResponse<Map<String, dynamic>>> getScore({required String userId}) {
    return post('/member/get_score', {'id': userId});
  }

  // ─────────────────────────────────────────────────────────────
  // MESSAGE APIs
  // ────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> getMessages({
    required String userId,
  }) {
    return post('/message', {'id': userId});
  }

  Future<ApiResponse<Map<String, dynamic>>> markMessageAsRead({
    required String messageId,
  }) {
    return post('/message/mark_as_read', {'message_id': messageId});
  }

  Future<ApiResponse<Map<String, dynamic>>> getUnreadMessageCount({
    required String userId,
  }) {
    return post('/message/unread_message_count', {'id': userId});
  }
}
