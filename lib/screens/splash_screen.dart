import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../widgets/error_state.dart';

/// Shown while `AuthController.build()` reads storage and validates the
/// token via `GET /me`. The router's redirect logic moves away from this
/// screen automatically once that resolves — this screen has no
/// navigation logic of its own.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);

    return Scaffold(
      body: authAsync.when(
        data: (_) => const Center(child: CircularProgressIndicator()),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorState(
          message: 'Could not connect. Check your internet connection and try again.',
          onRetry: () => ref.invalidate(authControllerProvider),
        ),
      ),
    );
  }
}
