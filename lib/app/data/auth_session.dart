import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSession {
  AuthSession._();

  static const _storage = FlutterSecureStorage();
  static const _accessTokenKey = 'soilsense_access_token';
  static const _userNameKey = 'soilsense_user_name';
  static const _onboardingCompletedKey = 'soilsense_onboarding_completed';

  static Future<String?> readAccessToken() => _read(_accessTokenKey);

  static Future<String?> readUserName() => _read(_userNameKey);

  static Future<void> saveAccessToken(String token) =>
      _write(_accessTokenKey, token);

  static Future<void> saveUserName(String name) => _write(_userNameKey, name);

  static Future<bool> hasCompletedOnboarding() async =>
      await _read(_onboardingCompletedKey) == 'true';

  static Future<void> completeOnboarding() =>
      _write(_onboardingCompletedKey, 'true');

  static Future<void> clear() async {
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _userNameKey);
    } catch (_) {
      // Allows the UI to remain usable on unsupported development targets.
    }
  }

  static Future<String?> _read(String key) async {
    try {
      return await _storage
          .read(key: key)
          .timeout(const Duration(milliseconds: 250));
    } catch (_) {
      // Allows the UI to remain usable on unsupported development targets.
      return null;
    }
  }

  static Future<void> _write(String key, String value) async {
    try {
      await _storage
          .write(key: key, value: value)
          .timeout(const Duration(milliseconds: 250));
    } catch (_) {
      // Allows the UI to remain usable on unsupported development targets.
    }
  }
}
