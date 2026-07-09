import 'package:dio/dio.dart';

import 'auth_interceptor.dart';

/// Two separate Dio instances rather than one Dio with a mutable baseUrl:
/// the MCP lookup call and the school API call have genuinely different
/// auth (none vs Bearer) and error semantics, and conflating them risks
/// accidentally sending a token to the MCP or vice versa.
class ApiClient {
  ApiClient({required String mcpBaseUrl, this.onUnauthenticated})
      : authInterceptor = AuthInterceptor(onUnauthenticated: onUnauthenticated),
        mcpDio = Dio(
          BaseOptions(
            baseUrl: mcpBaseUrl,
            headers: const {'Accept': 'application/json'},
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ),
        schoolDio = Dio(
          BaseOptions(
            headers: const {'Accept': 'application/json'},
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ) {
    schoolDio.interceptors.add(authInterceptor);
  }

  final void Function()? onUnauthenticated;
  final AuthInterceptor authInterceptor;

  /// Unauthenticated — only ever talks to the MCP's public lookup endpoint.
  final Dio mcpDio;

  /// The resolved school's own API. `baseUrl` is set once the school is
  /// known (see [configureSchool]) since it can't be a compile-time
  /// constant — every school is a separately deployed instance.
  final Dio schoolDio;

  void configureSchool(String apiBase) {
    schoolDio.options.baseUrl = apiBase;
  }

  void setToken(String? token) => authInterceptor.setToken(token);
}
