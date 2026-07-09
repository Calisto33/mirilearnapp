import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import '../models/school.dart';
import '../storage/school_storage.dart';
import '../storage/token_storage.dart';
import '../storage/user_cache.dart';
import 'api_providers.dart';

enum AuthStatus { needsSchool, needsLogin, authenticated }

class AuthState {
  final AuthStatus status;
  final School? school;

  const AuthState({required this.status, this.school});

  AuthState copyWith({AuthStatus? status, School? school}) {
    return AuthState(status: status ?? this.status, school: school ?? this.school);
  }
}

/// Gates the whole app. `build()` runs the boot sequence once (read stored
/// school + token, validate the token via `GET /me` if present) and
/// `go_router`'s redirect logic watches this to decide which screen to
/// show — see router/app_router.dart.
class AuthController extends AsyncNotifier<AuthState> {
  final _tokenStorage = TokenStorage();
  final _schoolStorage = SchoolStorage();
  final _userCache = UserCache();

  @override
  FutureOr<AuthState> build() async {
    final school = await _schoolStorage.read();
    if (school == null) {
      return const AuthState(status: AuthStatus.needsSchool);
    }

    ref.read(apiClientProvider).configureSchool(school.apiBase);

    final token = await _tokenStorage.read();
    if (token == null) {
      return AuthState(status: AuthStatus.needsLogin, school: school);
    }

    ref.read(apiClientProvider).setToken(token);

    try {
      final user = await ref.read(authApiProvider).me();
      await _userCache.write(user);
      return AuthState(status: AuthStatus.authenticated, school: school);
    } on ApiException catch (e) {
      if (e.isUnauthenticated) {
        await _tokenStorage.clear();
        ref.read(apiClientProvider).setToken(null);
        return AuthState(status: AuthStatus.needsLogin, school: school);
      }
      rethrow;
    }
  }

  Future<void> selectSchool(School school) async {
    await _schoolStorage.write(school);
    ref.read(apiClientProvider).configureSchool(school.apiBase);
    state = AsyncData(AuthState(status: AuthStatus.needsLogin, school: school));
  }

  /// Throws [ApiException] on failure (wrong credentials, non-parent
  /// account, validation errors) — the login screen catches this directly
  /// and shows inline errors rather than routing through [state].
  Future<void> login({required String email, required String password}) async {
    final school = state.value?.school;
    if (school == null) {
      throw StateError('login() called before a school was selected');
    }

    final result = await ref.read(authApiProvider).login(
          email: email,
          password: password,
          deviceName: 'mobile-app',
        );

    await _tokenStorage.write(result.token);
    await _userCache.write(result.user);
    ref.read(apiClientProvider).setToken(result.token);
    state = AsyncData(AuthState(status: AuthStatus.authenticated, school: school));
  }

  Future<void> logout() async {
    final school = state.value?.school;
    try {
      await ref.read(authApiProvider).logout();
    } catch (_) {
      // Best-effort — the token is being forgotten locally either way.
    }
    await _tokenStorage.clear();
    await _userCache.clear();
    ref.read(apiClientProvider).setToken(null);
    state = AsyncData(AuthState(status: AuthStatus.needsLogin, school: school));
  }

  /// Called by the auth interceptor's `onUnauthenticated` callback on a
  /// real 401 from the API — the interceptor is synchronous, so cleanup is
  /// fire-and-forget rather than awaited.
  void forceLogout() {
    final school = state.value?.school;
    unawaited(_tokenStorage.clear());
    unawaited(_userCache.clear());
    ref.read(apiClientProvider).setToken(null);
    state = AsyncData(AuthState(status: AuthStatus.needsLogin, school: school));
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);
