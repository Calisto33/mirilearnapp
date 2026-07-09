import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/notice.dart';
import '../providers/auth_provider.dart';
import '../screens/attendance/attendance_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/fees/fees_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/notices/notice_detail_screen.dart';
import '../screens/notices/notices_screen.dart';
import '../screens/payment/ecocash_polling_screen.dart';
import '../screens/payment/payment_channel_screen.dart';
import '../screens/payment/payment_result_screen.dart';
import '../screens/school_code/school_code_screen.dart';
import '../screens/shell/app_shell.dart';
import '../screens/splash_screen.dart';

/// Notifies go_router's `redirect` to re-run for the *current* location
/// whenever auth state changes (login, logout, forced-logout-on-401) —
/// without this, redirect only re-evaluates on an actual navigation
/// attempt, which wouldn't fire e.g. when a background 401 logs you out
/// while sitting on a screen.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      if (authAsync.isLoading) {
        return loc == '/splash' ? null : '/splash';
      }

      final authState = authAsync.value;
      if (authState == null) {
        // Boot failed (e.g. no network) — stay on splash, which shows the
        // error + a retry button rather than bouncing anywhere.
        return loc == '/splash' ? null : '/splash';
      }

      final onSchoolCode = loc == '/school-code';
      final onLogin = loc == '/login';

      switch (authState.status) {
        case AuthStatus.needsSchool:
          return onSchoolCode ? null : '/school-code';
        case AuthStatus.needsLogin:
          return onLogin ? null : '/login';
        case AuthStatus.authenticated:
          return (onSchoolCode || onLogin || loc == '/splash') ? '/' : null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/school-code', builder: (context, state) => const SchoolCodeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(path: '/notices', builder: (context, state) => const NoticesScreen()),
        ],
      ),
      GoRoute(
        path: '/notices/:noticeId',
        builder: (context, state) => NoticeDetailScreen(
          noticeId: int.parse(state.pathParameters['noticeId']!),
          notice: state.extra as Notice?,
        ),
      ),
      GoRoute(
        path: '/children/:studentId/fees',
        builder: (context, state) => FeesScreen(
          studentId: int.parse(state.pathParameters['studentId']!),
          studentName: state.extra as String? ?? '',
        ),
      ),
      GoRoute(
        path: '/children/:studentId/attendance',
        builder: (context, state) => AttendanceScreen(
          studentId: int.parse(state.pathParameters['studentId']!),
          studentName: state.extra as String? ?? '',
        ),
      ),
      GoRoute(
        path: '/children/:studentId/fees/:feeId/pay',
        builder: (context, state) => PaymentChannelScreen(
          studentId: int.parse(state.pathParameters['studentId']!),
          studentFeeId: int.parse(state.pathParameters['feeId']!),
          balance: state.extra as double? ?? 0,
        ),
      ),
      GoRoute(
        path: '/payments/:transactionId/wait',
        builder: (context, state) => EcocashPollingScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
          studentId: (state.extra as Map?)?['studentId'] as int?,
        ),
      ),
      GoRoute(
        path: '/payments/:transactionId/result',
        builder: (context, state) => PaymentResultScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
          studentId: (state.extra as Map?)?['studentId'] as int?,
        ),
      ),
    ],
  );
});
