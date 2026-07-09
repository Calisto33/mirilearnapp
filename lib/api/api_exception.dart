import 'package:dio/dio.dart';

/// Laravel's standard error shape is `{"message": "...", "errors": {...}}`
/// for 422s, or just `{"message": "..."}` for 401/403/404/500. This parses
/// either into one exception type so callers don't hand-parse response
/// bodies themselves.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  const ApiException({required this.message, this.statusCode, this.errors});

  factory ApiException.fromDioException(DioException e) {
    final response = e.response;
    if (response == null) {
      return ApiException(
        message: _networkErrorMessage(e),
        statusCode: null,
      );
    }

    final data = response.data;
    String message = 'Something went wrong. Please try again.';
    Map<String, List<String>>? errors;

    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        message = data['message'] as String;
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map<String, dynamic>) {
        errors = rawErrors.map(
          (key, value) => MapEntry(
            key,
            (value as List).map((v) => v.toString()).toList(),
          ),
        );
      }
    }

    if (response.statusCode == 403 && data is Map<String, dynamic> && data['feature'] != null) {
      return FeatureUnavailableException(
        feature: data['feature'] as String,
        message: message,
      );
    }

    return ApiException(
      message: message,
      statusCode: response.statusCode,
      errors: errors,
    );
  }

  static String _networkErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  bool get isUnauthenticated => statusCode == 401;

  @override
  String toString() => message;
}

/// The `feature:fees`-style 403 — the school's tier doesn't include this
/// feature, distinct from a plain permission failure.
class FeatureUnavailableException extends ApiException {
  final String feature;

  const FeatureUnavailableException({required this.feature, required super.message})
      : super(statusCode: 403);
}
