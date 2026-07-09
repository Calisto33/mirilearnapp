import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/school.dart';
import 'auth_provider.dart';

/// Convenience derived provider for screens that just need the resolved
/// school (e.g. to show its name), without caring about auth status.
final resolvedSchoolProvider = Provider<School?>((ref) {
  return ref.watch(authControllerProvider).value?.school;
});
