import 'package:dio/dio.dart';

import '../../models/school.dart';
import '../api_client.dart';
import '../api_exception.dart';

class SchoolLookupApi {
  SchoolLookupApi(this._client);

  final ApiClient _client;

  /// Exact-code lookup only — no search/directory endpoint exists (a
  /// deliberate product decision, see Phase 1). Returns null on a 404
  /// (unknown or non-active slug) rather than throwing, since "not found"
  /// is an expected, common outcome here, not an error state.
  Future<School?> lookup(String slug) async {
    try {
      final response = await _client.mcpDio.get<Map<String, dynamic>>('/api/schools/$slug');
      return School.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw ApiException.fromDioException(e);
    }
  }
}
