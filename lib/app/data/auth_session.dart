import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSession {
  AuthSession._();

  static const _storage = FlutterSecureStorage();
  static final Map<String, String> _memoryCache = {};
  static const _accessTokenKey = 'soilsense_access_token';
  static const _refreshTokenKey = 'soilsense_refresh_token';
  static const _userNameKey = 'soilsense_user_name';
  static const _onboardingCompletedKey = 'soilsense_onboarding_completed';

  static bool get _isTestEnvironment =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  static Future<String?> readAccessToken() => _read(_accessTokenKey);

  static Future<String?> readRefreshToken() => _read(_refreshTokenKey);

  static Future<String?> readUserName() => _read(_userNameKey);

  static Future<void> saveAccessToken(String token) =>
      _write(_accessTokenKey, token);

  static Future<void> saveRefreshToken(String token) =>
      _write(_refreshTokenKey, token);

  static Future<void> saveUserName(String name) => _write(_userNameKey, name);

  static Future<bool> hasCompletedOnboarding() async =>
      await _read(_onboardingCompletedKey) == 'true';

  static Future<void> completeOnboarding() =>
      _write(_onboardingCompletedKey, 'true');

  static Future<void> clear() async {
    _memoryCache.remove(_accessTokenKey);
    _memoryCache.remove(_refreshTokenKey);
    _memoryCache.remove(_userNameKey);
    if (_isTestEnvironment) return;
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userNameKey);
    } catch (_) {
      // Allows the UI to remain usable on unsupported development targets.
    }
  }

  static Future<String?> _read(String key) async {
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }
    if (_isTestEnvironment) {
      return _memoryCache[key];
    }
    try {
      final value = await _storage.read(key: key);
      if (value != null) {
        _memoryCache[key] = value;
      }
      return value;
    } catch (_) {
      return _memoryCache[key];
    }
  }

  static Future<void> _write(String key, String value) async {
    _memoryCache[key] = value;
    if (_isTestEnvironment) return;
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Allows the UI to remain usable on unsupported development targets.
    }
  }
}

