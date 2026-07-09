import 'package:dio/dio.dart';

import '../../models/user.dart';
import '../api_client.dart';
import '../api_exception.dart';

class LoginResult {
  final String token;
  final AppUser user;

  const LoginResult({required this.token, required this.user});
}

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<LoginResult> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    try {
      final response = await _client.schoolDio.post<Map<String, dynamic>>(
        '/api/v1/auth/login',
        data: {'email': email, 'password': password, 'device_name': deviceName},
      );
      final data = response.data!;
      return LoginResult(
        token: data['token'] as String,
        user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.schoolDio.post('/api/v1/auth/logout');
    } on DioException catch (e) {
      // A logout that fails server-side (e.g. token already expired) still
      // means the client should forget the token locally — don't block the
      // caller on this.
      if (e.response?.statusCode != 401) {
        throw ApiException.fromDioException(e);
      }
    }
  }

  Future<AppUser> me() async {
    try {
      final response = await _client.schoolDio.get<Map<String, dynamic>>('/api/v1/me');
      return AppUser.fromJson(response.data!['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
