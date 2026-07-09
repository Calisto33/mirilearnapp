import 'package:dio/dio.dart';

import '../../models/attendance_record.dart';
import '../../models/fee_summary.dart';
import '../../models/notice.dart';
import '../../models/page_meta.dart';
import '../../models/paginated_response.dart';
import '../../models/paynow_transaction.dart';
import '../../models/student.dart';
import '../../models/student_fee.dart';
import '../api_client.dart';
import '../api_exception.dart';

class FeesResult {
  final FeeSummary summary;
  final List<StudentFee> fees;

  const FeesResult({required this.summary, required this.fees});
}

class AttendanceResult {
  final double? percent;
  final PaginatedResponse<AttendanceRecord> page;

  const AttendanceResult({required this.percent, required this.page});
}

class PaynowInitiateResult {
  final int transactionId;
  final String channel;
  final String? redirectUrl;

  const PaynowInitiateResult({
    required this.transactionId,
    required this.channel,
    required this.redirectUrl,
  });
}

class ParentApi {
  ParentApi(this._client);

  final ApiClient _client;

  Future<List<Student>> children() async {
    try {
      final response = await _client.schoolDio.get<Map<String, dynamic>>('/api/v1/parent/children');
      final list = response.data!['children'] as List;
      return list.map((e) => Student.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<FeesResult> fees(int studentId) async {
    try {
      final response = await _client.schoolDio
          .get<Map<String, dynamic>>('/api/v1/parent/students/$studentId/fees');
      final data = response.data!;
      final feesList = data['fees'] as List;
      return FeesResult(
        summary: FeeSummary.fromJson(data['summary'] as Map<String, dynamic>),
        fees: feesList.map((e) => StudentFee.fromJson(e as Map<String, dynamic>)).toList(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AttendanceResult> attendance(int studentId, {int page = 1}) async {
    try {
      final response = await _client.schoolDio.get<Map<String, dynamic>>(
        '/api/v1/parent/students/$studentId/attendance',
        queryParameters: {'page': page},
      );
      final data = response.data!;
      final records = (data['records'] as List)
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      return AttendanceResult(
        percent: (data['percent'] as num?)?.toDouble(),
        page: PaginatedResponse(
          items: records,
          meta: PageMeta.fromJson(data['meta'] as Map<String, dynamic>),
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaginatedResponse<Notice>> notices({int page = 1}) async {
    try {
      final response = await _client.schoolDio.get<Map<String, dynamic>>(
        '/api/v1/parent/notices',
        queryParameters: {'page': page},
      );
      final data = response.data!;
      final notices =
          (data['notices'] as List).map((e) => Notice.fromJson(e as Map<String, dynamic>)).toList();
      return PaginatedResponse(
        items: notices,
        meta: PageMeta.fromJson(data['meta'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaynowInitiateResult> initiatePayment({
    required int studentFeeId,
    required String channel,
    required double amount,
    required String emailOrPhone,
  }) async {
    try {
      final response = await _client.schoolDio.post<Map<String, dynamic>>(
        '/api/v1/parent/fees/$studentFeeId/paynow',
        data: {'channel': channel, 'amount': amount, 'email_or_phone': emailOrPhone},
      );
      final data = response.data!;
      return PaynowInitiateResult(
        transactionId: data['transaction_id'] as int,
        channel: data['channel'] as String,
        redirectUrl: data['redirect_url'] as String?,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaynowTransaction> paymentStatus(int transactionId) async {
    try {
      final response = await _client.schoolDio
          .get<Map<String, dynamic>>('/api/v1/parent/payments/$transactionId/status');
      return PaynowTransaction.fromJson(response.data!['transaction'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
