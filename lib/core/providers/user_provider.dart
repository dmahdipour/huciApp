import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../network/api_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  // Getters for easy access
  int get token => _currentUser?.token ?? 0;
  int get score => _currentUser?.score ?? 0;
  String get displayName => _currentUser?.displayName ?? 'User';
  String get memberType => _currentUser?.memberType ?? 'Public';
  DateTime? get registerDateTime => _currentUser?.registerDate;
  int get daysSinceRegistration => _currentUser?.daysSinceRegistration ?? 0;
  int get notificationCount => _currentUser?.notificationCount ?? 0;
  int get referralCode => _currentUser?.referralCode ?? 0;
  String get email => _currentUser?.email ?? '';
  int get userId => _currentUser?.id ?? 0;
  String? get avatarUrl {
    final avatar = _currentUser?.avatar?.trim();
    if (avatar == null || avatar.isEmpty || avatar == '-') return null;

    final url = ApiService.instance.getMediaThumbnailUrl(avatar);
    return url.isEmpty ? null : url;
  }

  Future<void> loadUserFromPrefs() async {
    if (_isInitialized) return;

    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');
      final authToken = prefs.getString('auth_token');

      debugPrint('🔍 Loading from prefs...');
      if (authToken != null) {
        ApiService.instance.setAuthToken(authToken);
        debugPrint('✅ Token restored to ApiService');
      }

      if (userData != null) {
        final Map<String, dynamic> jsonMap = jsonDecode(userData);
        _currentUser = UserModel.fromJson(jsonMap);
        debugPrint('👤 User loaded: ${_currentUser?.displayName}');
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('  Error loading user from prefs: $e');
      _currentUser = null;
      _isInitialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser(UserModel user) async {
    _currentUser = user;
    await _saveToPrefs();
    notifyListeners();
  }

  Future<void> setAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    ApiService.instance.setAuthToken(token);
    notifyListeners();
  }

  Future<void> updateToken(int newToken) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(token: newToken);
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> updateScore(int newScore) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(score: newScore);
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> updateNotificationCount(int count) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(notificationCount: count);
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('is_logged_in');
    await prefs.remove('auth_token');
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    if (_currentUser != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));
    }
  }

  void addPointsLocally(int points) {
    if (_currentUser != null) {
      final currentScore = _currentUser!.score;
      _currentUser = _currentUser!.copyWith(score: currentScore + points);
      _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> fetchScoreFromApi() async {
    try {
      final response = await ApiService.instance.getScore();

      if (response.success && response.data != null) {
        final dynamic data = response.data;
        int? newScore;

        if (data is Map) {
          newScore = data['score'] as int?;
        } else if (data is int) {
          newScore = data;
        }

        if (newScore != null &&
            _currentUser != null &&
            _currentUser!.score != newScore) {
          _currentUser = _currentUser!.copyWith(score: newScore);
          await _saveToPrefs();
          notifyListeners();
          debugPrint('Score synced from API: $newScore');
        }
      }
    } catch (e) {
      debugPrint('Error fetching score from API: $e');
    }
  }
}
