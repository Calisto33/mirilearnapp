import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/paynow_transaction.dart';
import '../../providers/fees_provider.dart';
import '../../providers/payment_provider.dart';

class PaymentResultScreen extends ConsumerWidget {
  const PaymentResultScreen({super.key, required this.transactionId, this.studentId});

  final int transactionId;
  final int? studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(paymentStatusProvider(transactionId));
    final txn = statusAsync.value;

    final (icon, color, message) = switch (txn?.status) {
      PaynowStatus.paid => (Icons.check_circle, Colors.green, 'Payment received. Thank you!'),
      PaynowStatus.cancelled => (Icons.cancel, Colors.red, 'The payment was cancelled.'),
      PaynowStatus.failed => (Icons.error, Colors.red, 'The payment failed. Please try again.'),
      _ => (
          Icons.hourglass_top,
          Colors.orange,
          "The payment is still being processed. It may complete shortly — check the fee balance again in a few minutes."
        ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: color),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  final id = studentId;
                  if (id != null) {
                    ref.invalidate(feesProvider(id));
                    context.go('/children/$id/fees', extra: '');
                  } else {
                    context.go('/');
                  }
                },
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
