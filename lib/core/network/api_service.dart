import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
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

  // Future<ApiResponse<Map<String, dynamic>>> _request({
  //   required String method,
  //   required String endpoint,
  //   Map<String, dynamic>? body,
  //   bool unwrapDataField = false,
  // }) async {
  //   final uri = Uri.parse('$_baseUrl$_apiVersion$endpoint');
  //   try {
  //     final http.Response raw;
  //     if (method == 'GET') {
  //       raw = await http.get(uri, headers: _headers).timeout(_timeout);
  //     } else {
  //       raw = await http
  //           .post(uri, headers: _headers, body: jsonEncode(body ?? {}))
  //           .timeout(_timeout);
  //     }

  //     final bool isSuccess = raw.statusCode >= 200 && raw.statusCode < 300;

  //     Map<String, dynamic>? decoded;
  //     try {
  //       decoded = jsonDecode(raw.body) as Map<String, dynamic>?;
  //     } catch (_) {
  //       decoded = null;
  //     }

  //     final String message =
  //         decoded?['message'] as String? ??
  //         'Unknown error (Status: ${raw.statusCode})';

  //     final dynamic responseData =
  //         unwrapDataField ? (decoded?['data']) : decoded;

  //     return ApiResponse(
  //       success: isSuccess,
  //       statusCode: raw.statusCode,
  //       data: responseData,
  //       message: message,
  //     );
  //   } on TimeoutException {
  //     debugPrint('⏱ Timeout: $method $endpoint');
  //     return const ApiResponse(
  //       success: false,
  //       statusCode: 0,
  //       message: 'Request timed out. Please try again.',
  //     );
  //   } catch (e) {
  //     debugPrint('❌ Network error: $method $endpoint — $e');
  //     return ApiResponse(
  //       success: false,
  //       statusCode: 0,
  //       message: 'Network error: $e',
  //     );
  //   }
  // }

  Future<ApiResponse<Map<String, dynamic>>> _request({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    bool unwrapDataField = false,
  }) async {
    final uri = Uri.parse('$_baseUrl$_apiVersion$endpoint');

    // 🔍 DEBUG: Print headers
    debugPrint('🔐 AUTH TOKEN: ${_authToken ?? "NULL"}');
    debugPrint(' HEADERS: $_headers');
    debugPrint('🚀 API $method: $uri');
    if (body != null) {
      debugPrint('📦 Body: ${jsonEncode(body)}');
    }

    try {
      final http.Response raw;
      if (method == 'GET') {
        raw = await http.get(uri, headers: _headers).timeout(_timeout);
      } else {
        raw = await http
            .post(uri, headers: _headers, body: jsonEncode(body ?? {}))
            .timeout(_timeout);
      }

      debugPrint('📥 Response (${raw.statusCode}): ${raw.body}');

      final bool isSuccess = raw.statusCode >= 200 && raw.statusCode < 300;

      if (raw.statusCode == 401) {
        debugPrint('401 unauthorized: Token expired. Clearing old session... ');
        clearAuthToken();

        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user_data');
      }

      Map<String, dynamic>? decoded;
      try {
        decoded = jsonDecode(raw.body) as Map<String, dynamic>?;
      } catch (_) {
        decoded = null;
      }

      final String message =
          decoded?['message'] as String? ??
          decoded?['error'] as String? ??
          'Unknown error (Status: ${raw.statusCode})';

      final dynamic responseData =
          unwrapDataField ? (decoded?['data']) : decoded;

      return ApiResponse(
        success: isSuccess,
        statusCode: raw.statusCode,
        data: responseData,
        message: message,
      );
    } on TimeoutException {
      debugPrint(' Timeout: $method $endpoint');
      return ApiResponse(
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

  Future<ApiResponse<Map<String, dynamic>>> get(String endpoint) =>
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

  Future<ApiResponse<dynamic>> getScore() async {
    final response = await post('/member/get_score', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // SETTINGS / CONFIG APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<dynamic>> getReferralScore() async {
    final response = await post('/setting', {'name': 'Referal_Score'});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // MESSAGE APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<dynamic>> getMessages() async {
    // We call post, then manually extract the inner 'data' array
    final response = await post('/message', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'], // This extracts the [] list
      message: response.message,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> markMessageAsRead({
    required String messageId,
  }) {
    return post('/message/mark_as_read', {'message_id': messageId});
  }

  Future<ApiResponse<dynamic>> getUnreadMessageCount() async {
    // We call post, then manually extract the inner 'data' object
    final response = await post('/message/unread_message_count', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // REFERRALS APIs
  // ─────────────────────────────────────────────────────────────
  Future<ApiResponse<dynamic>> getReferrals() async {
    final response = await post('/member/referals', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }
}
