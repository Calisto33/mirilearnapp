import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import 'error_state.dart';

/// Generic loading/error/data switcher for every `AsyncValue<T>`-backed
/// screen — the one place error-message mapping lives, so no screen
/// hand-rolls its own spinner/try-catch UI.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (d) => data(context, d),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return ErrorState(message: _messageFor(error), onRetry: onRetry);
      },
    );
  }

  String _messageFor(Object error) {
    if (error is FeatureUnavailableException) {
      return "This feature isn't available on your school's plan.";
    }
    if (error is ApiException) {
      if (error.isUnauthenticated) {
        return 'Your session has expired. Please log in again.';
      }
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
