import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/payment_provider.dart';

/// Shown immediately after initiating a payment — for EcoCash, this is
/// where the parent waits for the phone-side approval prompt; for Paynow
/// web checkout, this is shown after the in-app browser tab was opened,
/// since there's no return-URL callback into the app to rely on (Phase 1
/// API design). Either way, this screen just watches the poll loop and
/// moves on once the transaction reaches a terminal status.
class EcocashPollingScreen extends ConsumerWidget {
  const EcocashPollingScreen({super.key, required this.transactionId, this.studentId});

  final int transactionId;
  final int? studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(paymentStatusProvider(transactionId), (previous, next) {
      final txn = next.value;
      if (txn != null && txn.isTerminal) {
        context.pushReplacement(
          '/payments/$transactionId/result',
          extra: {'studentId': studentId},
        );
      }
    });

    final statusAsync = ref.watch(paymentStatusProvider(transactionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Processing payment')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              Text(
                statusAsync.isLoading
                    ? 'Checking payment status...'
                    : 'Waiting for the payment to complete...\nIf you approved on your phone or in the browser, this will update automatically.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.pushReplacement(
                  '/payments/$transactionId/result',
                  extra: {'studentId': studentId},
                ),
                child: const Text("I'll check back later"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
