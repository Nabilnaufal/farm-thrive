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
      throw StateError('API belum dikonfigurasi. Tambahkan API_BASE_URL.');
    }

    final response = await post(
      isRegistering ? '/api/v1/auth/register' : '/api/v1/auth/login',
      {if (isRegistering) 'name': name, 'email': email, 'password': password},
      contentType: 'application/json',
    );
    final body = response.body;
    if (!response.isOk || body is! Map) {
      final detail = body is Map ? body['detail']?.toString() : null;
      if (detail != null && detail.isNotEmpty) throw StateError(detail);
      if (response.statusCode == null) {
        throw StateError(
          'Tidak dapat terhubung ke API. Pastikan backend aktif dan API_BASE_URL sesuai.',
        );
      }
      throw StateError(
        'Autentikasi tidak dapat diproses (HTTP ${response.statusCode}).',
      );
    }
    if (body['requires_email_confirmation'] == true) {
      return const AuthenticationResult(requiresEmailConfirmation: true);
    }
    final token = body['access_token']?.toString();
    if (token == null || token.isEmpty) {
      throw StateError('Server tidak mengembalikan token sesi.');
    }
    await AuthSession.saveAccessToken(token);
    final user = body['user'];
    if (user is Map) {
      final name = user['name']?.toString().trim();
      if (name != null && name.isNotEmpty) await AuthSession.saveUserName(name);
    }
    return const AuthenticationResult();
  }
}

class AuthenticationResult {
  const AuthenticationResult({this.requiresEmailConfirmation = false});

  final bool requiresEmailConfirmation;
}
