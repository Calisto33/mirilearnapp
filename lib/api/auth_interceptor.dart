import 'package:dio/dio.dart';

/// Attaches the Bearer token to every request on the school API client, and
/// reacts to a 401 by clearing it and notifying whoever's listening (the
/// auth controller, wired up in `providers/auth_provider.dart` — kept out
/// of this class to avoid this API-layer file depending on Riverpod).
///
/// The token is held in a plain field, not read from secure storage per
/// request — interceptors run synchronously, so an `await` here isn't an
/// option. `setToken`/`clearToken` keep this in sync with storage.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({this.onUnauthenticated});

  String? _token;
  final void Function()? onUnauthenticated;

  void setToken(String? token) => _token = token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_token != null) {
      options.headers['Authorization'] = 'Bearer $_token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _token = null;
      onUnauthenticated?.call();
    }
    handler.next(err);
  }
}
