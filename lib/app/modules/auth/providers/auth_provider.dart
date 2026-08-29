import 'package:get/get.dart';

import '../../../data/auth_session.dart';

class AuthProvider extends GetConnect {
  AuthProvider() {
    if (_apiBaseUrl.isNotEmpty) httpClient.baseUrl = _apiBaseUrl;
  }

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  bool get isBackendConfigured => _apiBaseUrl.isNotEmpty;

  Future<AuthenticationResult> authenticate({
    required bool isRegistering,
    required String name,
    required String email,
    required String password,
  }) async {
    if (!isBackendConfigured) {
      throw StateError('Layanan belum siap. Silakan coba lagi beberapa saat.');
    }

    final response = await post(
      isRegistering ? '/api/v1/auth/register' : '/api/v1/auth/login',
      {if (isRegistering) 'name': name, 'email': email, 'password': password},
      contentType: 'application/json',
    );
    return _readAuthenticationResponse(response);
  }

  Future<AuthenticationResult> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    if (!isBackendConfigured) {
      throw StateError('Layanan belum siap. Silakan coba lagi beberapa saat.');
    }
    final response = await post('/api/v1/auth/verify-email', {
      'email': email,
      'token': token,
    }, contentType: 'application/json');
    return _readAuthenticationResponse(response);
  }

  Future<AuthenticationResult> _readAuthenticationResponse(
    dynamic response,
  ) async {
    final body = response.body;
    if (!response.isOk || body is! Map) {
      final detail = body is Map ? body['detail']?.toString() : null;
      if (detail != null && detail.isNotEmpty) throw StateError(detail);
      if (response.statusCode == null) {
        throw StateError(
          'Kami belum dapat terhubung ke layanan. Periksa koneksi internet Anda.',
        );
      }
      throw StateError(
        'Data akun belum dapat diproses. Periksa kembali email dan kata sandi Anda.',
      );
    }
    if (body['requires_email_confirmation'] == true) {
      return const AuthenticationResult(requiresEmailConfirmation: true);
    }
    final token = body['access_token']?.toString();
    final refreshToken = body['refresh_token']?.toString();
    if (token == null || token.isEmpty) {
      throw StateError(
        'Akun belum siap digunakan. Pastikan email sudah dikonfirmasi, lalu coba masuk lagi.',
      );
    }
    await AuthSession.saveAccessToken(token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await AuthSession.saveRefreshToken(refreshToken);
    }
    final user = body['user'];
    if (user is Map) {
      final name = user['name']?.toString().trim();
      if (name != null && name.isNotEmpty) await AuthSession.saveUserName(name);
    }
    return const AuthenticationResult();
  }

  Future<bool> tryRefreshToken() async {
    if (!isBackendConfigured) return false;
    final refreshToken = await AuthSession.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final response = await post(
        '/api/v1/auth/refresh',
        {'refresh_token': refreshToken},
        contentType: 'application/json',
      );
      final body = response.body;
      if (response.isOk && body is Map && body['access_token'] != null) {
        final newAccessToken = body['access_token'].toString();
        final newRefreshToken =
            body['refresh_token']?.toString() ?? refreshToken;
        await AuthSession.saveAccessToken(newAccessToken);
        await AuthSession.saveRefreshToken(newRefreshToken);
        return true;
      }
    } catch (_) {}
    return false;
  }
}

class AuthenticationResult {
  const AuthenticationResult({this.requiresEmailConfirmation = false});

  final bool requiresEmailConfirmation;
}
