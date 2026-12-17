import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_response.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const String _baseUrl = 'https://api.chanceflip.ir';
  static const String _apiVersion = '/api/v2';
  static const Duration _timeout = Duration(seconds: 15);

  String? _authToken;

  void setAuthToken(String token) => _authToken = token;
  void clearAuthToken() => _authToken = null;

  String? _normalizeAvatarPath(String? avatarPath) {
    var path = avatarPath?.trim();
    if (path == null || path.isEmpty) return null;

    if (path.length >= 2 &&
        ((path.startsWith('`') && path.endsWith('`')) ||
            (path.startsWith('"') && path.endsWith('"')) ||
            (path.startsWith("'") && path.endsWith("'")))) {
      path = path.substring(1, path.length - 1).trim();
    }
    if (path.isEmpty || path == '-') return null;

    final uri = Uri.tryParse(path);
    final segments =
        uri != null && uri.hasAuthority ? uri.pathSegments : path.split('/');
    if (segments.isNotEmpty && segments.last == '-') {
      return null;
    }
    return path;
  }

  Future<void> _ensureAuthToken() async {
    if (_authToken == null || _authToken!.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('auth_token');
      if (savedToken != null && savedToken.isNotEmpty) {
        _authToken = savedToken;
        debugPrint('✅ Token auto-restored from SharedPreferences');
      }
    }
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  Future<ApiResponse<Map<String, dynamic>>> _request({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    bool unwrapDataField = false,
  }) async {
    await _ensureAuthToken();
    final uri = Uri.parse('$_baseUrl$_apiVersion$endpoint');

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

      final bool isSuccess =
          (raw.statusCode >= 200 && raw.statusCode < 300) ||
          raw.statusCode == 302;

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

      if (isSuccess && decoded != null) {
        // Check top-level 'token'
        final freshToken = decoded['token'];
        if (freshToken is String &&
            freshToken.isNotEmpty &&
            freshToken != _authToken) {
          _authToken = freshToken;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', freshToken);
          debugPrint('🔄 Token refreshed from API response (top-level)');
        }
        // Also check nested 'data.token' (some endpoints wrap it)
        final data = decoded['data'];
        if (data is Map<String, dynamic>) {
          final nestedToken = data['token'];
          if (nestedToken is String &&
              nestedToken.isNotEmpty &&
              nestedToken != _authToken) {
            _authToken = nestedToken;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', nestedToken);
            debugPrint(
              '🔄 Token refreshed from API response (nested data.token)',
            );
          }
        }
      }

      final String message =
          decoded?['message'] as String? ??
          decoded?['error'] as String? ??
          (isSuccess ? 'Success' : 'Unknown error (Status: ${raw.statusCode})');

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
      debugPrint('  Network error: $method $endpoint — $e');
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
    final response = await post('/message', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> markMessageAsRead({
    required String messageId,
  }) {
    return post('/message/mark_as_read', {'message_id': messageId});
  }

  Future<ApiResponse<dynamic>> getUnreadMessageCount() async {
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

  // ─────────────────────────────────────────────────────────────
  // PROFILE APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<dynamic>> setProfile({
    String? email,
    String? userName,
    int? token,
    String? avatarPath,
  }) async {
    final Map<String, dynamic> body = {};

    if (email != null) body['email'] = email;
    if (userName != null) body['user_name'] = userName;
    if (token != null) body['token'] = token;

    if (avatarPath != null) {
      return _uploadAvatarWithMultipart(avatarPath, body);
    }

    return post('/member/set_profile', body);
  }

  Future<ApiResponse<dynamic>> _uploadAvatarWithMultipart(
    String filePath,
    Map<String, dynamic> fields,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl$_apiVersion/member/set_profile');
      final request = http.MultipartRequest('POST', uri);

      if (_authToken != null) {
        request.headers['Authorization'] = 'Bearer $_authToken';
      }

      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      debugPrint('📤 Uploading avatar from: $filePath');

      request.files.add(await http.MultipartFile.fromPath('avatar', filePath));

      debugPrint('🚀 Sending multipart request to: $uri');

      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint(
        '📥 Multipart Response (${response.statusCode}): ${response.body}',
      );

      final bool isSuccess =
          response.statusCode >= 200 && response.statusCode < 300;

      Map<String, dynamic>? decoded;
      try {
        decoded = jsonDecode(response.body) as Map<String, dynamic>?;
      } catch (_) {
        decoded = null;
      }

      // ✅ Also apply token refresh logic to multipart responses
      if (isSuccess && decoded != null) {
        final freshToken = decoded['token'];
        if (freshToken is String &&
            freshToken.isNotEmpty &&
            freshToken != _authToken) {
          _authToken = freshToken;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', freshToken);
          debugPrint('🔄 Token refreshed from multipart response');
        }
      }

      final String message =
          decoded?['message'] as String? ??
          decoded?['error'] as String? ??
          (isSuccess
              ? 'Success'
              : 'Unknown error (Status: ${response.statusCode})');

      return ApiResponse(
        success: isSuccess,
        statusCode: response.statusCode,
        data: decoded?['data'],
        message: message,
      );
    } catch (e) {
      debugPrint('  Error uploading avatar: $e');
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to upload image: $e',
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // HELPER METHODS
  // ────────────────────────────────────────────────────────────

  String getFullAvatarUrl(String? avatarPath) {
    final path = _normalizeAvatarPath(avatarPath);
    if (path == null) return '';
    if (path.startsWith('http')) return path;
    return '$_baseUrl/$path';
  }

  // ─────────────────────────────────────────────────────────────
  // GAME APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> checkGamePlayable() async {
    final response = await post('/game/chanceflip_playable', {});
    return ApiResponse<Map<String, dynamic>>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> submitGameScore({
    required int level,
  }) async {
    final response = await post('/game/chanceflip_submit_score', {
      'level': level,
    });
    return ApiResponse<Map<String, dynamic>>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // STORY APIs
  // ─────────────────────────────────────────────────────────────

  Future<ApiResponse<dynamic>> getStories() async {
    final response = await post('/story', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  Future<ApiResponse<dynamic>> getStorySentences({required int storyId}) async {
    final response = await post('/story/sentence', {'story_id': storyId});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data,
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // REPORT APIs
  // ─────────────────────────────────────────────────────────────
  Future<ApiResponse<dynamic>> getReportTypes({required String lang}) async {
    final response = await post('/report-types', {'lang': lang});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  Future<ApiResponse<dynamic>> submitReport({
    int? sentenceId,
    int? storyId,
    required int reportTypeId,
  }) async {
    final body = <String, dynamic>{'report_type_id': reportTypeId};
    if (sentenceId != null) body['sentence_id'] = sentenceId;
    if (storyId != null) body['story_id'] = storyId;

    final response = await post('/report', body);
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  // add new story api
  Future<ApiResponse<dynamic>> addNewSentence({
    required int storyId,
    required String sentence,
  }) async {
    final response = await post('/story/new_sentence', {
      'story_id': storyId,
      'sentence': sentence,
    });
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data,
      message: response.message,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // MEDIA APIs
  // ─────────────────────────────────────────────────────────────
  Future<ApiResponse<dynamic>> getMedia() async {
    final response = await post('/media', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  Future<ApiResponse<dynamic>> likeMedia({required int mediaId}) async {
    final response = await post('/media/like', {'media_id': mediaId});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data?['data'],
      message: response.message,
    );
  }

  String getMediaThumbnailUrl(String? path) {
    final p = (path ?? '').trim();
    if (p.isEmpty || p == '-' || p == 'null' || p == 'undefined') return '';
    if (p.startsWith('http')) return p;
    if (p.startsWith('/')) return '$_baseUrl$p';
    return '$_baseUrl/storage/$p';
  }

  Future<ApiResponse<dynamic>> getAppVersion() async {
    final response = await post('/setting', {'name': 'AppVersion'});
    String? version;
    if (response.success && response.data is Map<String, dynamic>) {
      final fullResponse = response.data as Map<String, dynamic>;
      final innerData = fullResponse['data'];

      if (innerData is Map<String, dynamic>) {
        version = innerData['value'] as String?;
      }
    }

    return ApiResponse<dynamic>(
      success: response.success && version != null,
      statusCode: response.statusCode,
      data: version,
      message: response.message,
    );
  }

  Future<ApiResponse<dynamic>> watchMedia({required int mediaId}) async {
    final response = await post('/media/watch', {'media_id': mediaId});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data,
      message: response.message,
    );
  }

  // Member Ranking based on score API
  Future<ApiResponse<dynamic>> getRank() async {
    final response = await post('/member/get_rank', {});
    return ApiResponse<dynamic>(
      success: response.success,
      statusCode: response.statusCode,
      data: response.data,
      message: response.message,
    );
  }
}
