import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/endpoints/auth_api.dart';
import '../api/endpoints/parent_api.dart';
import '../api/endpoints/school_lookup_api.dart';
import '../config/env.dart';
import 'auth_provider.dart';

/// `onUnauthenticated` is wired lazily (via `ref.read` inside the closure,
/// not at construction time) to avoid a circular dependency with
/// [authControllerProvider], which itself reads this provider to configure
/// the client. Safe because the closure only runs later, when a real 401
/// arrives — by which point every provider is already initialized.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    mcpBaseUrl: Env.mcpBaseUrl,
    onUnauthenticated: () => ref.read(authControllerProvider.notifier).forceLogout(),
  );
});

final schoolLookupApiProvider = Provider<SchoolLookupApi>((ref) {
  return SchoolLookupApi(ref.watch(apiClientProvider));
});

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(apiClientProvider));
});

final parentApiProvider = Provider<ParentApi>((ref) {
  return ParentApi(ref.watch(apiClientProvider));
});
