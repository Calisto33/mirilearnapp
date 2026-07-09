import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/student.dart';
import 'api_providers.dart';

final childrenProvider = FutureProvider<List<Student>>((ref) {
  return ref.watch(parentApiProvider).children();
});
