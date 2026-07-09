import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/endpoints/parent_api.dart';
import 'api_providers.dart';

final feesProvider = FutureProvider.family<FeesResult, int>((ref, studentId) {
  return ref.watch(parentApiProvider).fees(studentId);
});
