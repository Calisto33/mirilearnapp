import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/paynow_transaction.dart';
import 'api_providers.dart';

const _pollInterval = Duration(seconds: 4);
const _maxPollAttempts = 40; // ~2.5-3 min total, matches the Phase 1 API's own no-return-URL design

/// Polls `GET /payments/{id}/status` on an interval until the transaction
/// reaches a terminal status or the attempt cap is hit. There's no
/// browser-return callback for a mobile client to rely on (see Phase 1
/// notes), so this poll loop is the only way the app learns a payment
/// settled. Cap-hit is surfaced as "still pending", not a failure — the
/// payment may complete after the user stops watching.
class PaymentStatusController extends AsyncNotifier<PaynowTransaction> {
  PaymentStatusController(this.transactionId);

  final int transactionId;

  Timer? _timer;
  int _attempts = 0;

  @override
  FutureOr<PaynowTransaction> build() async {
    ref.onDispose(() => _timer?.cancel());
    final txn = await ref.read(parentApiProvider).paymentStatus(transactionId);
    if (!txn.isTerminal) {
      _scheduleNextPoll();
    }
    return txn;
  }

  void _scheduleNextPoll() {
    if (_attempts >= _maxPollAttempts) return;
    _timer = Timer(_pollInterval, _poll);
  }

  Future<void> _poll() async {
    _attempts++;
    try {
      final txn = await ref.read(parentApiProvider).paymentStatus(transactionId);
      state = AsyncData(txn);
      if (!txn.isTerminal) {
        _scheduleNextPoll();
      }
    } catch (_) {
      // A transient poll failure shouldn't kill the whole flow — just try
      // again on the next tick rather than surfacing an error state.
      _scheduleNextPoll();
    }
  }
}

final paymentStatusProvider =
    AsyncNotifierProvider.family<PaymentStatusController, PaynowTransaction, int>(
  (transactionId) => PaymentStatusController(transactionId),
);
