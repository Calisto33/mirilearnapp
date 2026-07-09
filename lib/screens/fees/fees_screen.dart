import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/student_fee.dart';
import '../../providers/fees_provider.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/status_chip.dart';

class FeesScreen extends ConsumerWidget {
  const FeesScreen({super.key, required this.studentId, required this.studentName});

  final int studentId;
  final String studentName;

  static final _currency = NumberFormat.currency(symbol: 'US\$ ');
  static final _date = DateFormat.yMMMd();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feesProvider(studentId));

    return Scaffold(
      appBar: AppBar(title: Text('Fees · $studentName')),
      body: AsyncValueView(
        value: feesAsync,
        onRetry: () => ref.invalidate(feesProvider(studentId)),
        data: (context, result) {
          return RefreshIndicator(
            onRefresh: () => ref.refresh(feesProvider(studentId).future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Outstanding balance', style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text(
                          _currency.format(result.summary.balance),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (result.summary.dueBy != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Due by ${_date.format(result.summary.dueBy!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...result.fees.map((fee) => _FeeTile(studentId: studentId, fee: fee)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FeeTile extends StatelessWidget {
  const _FeeTile({required this.studentId, required this.fee});

  final int studentId;
  final StudentFee fee;

  @override
  Widget build(BuildContext context) {
    final canPay = fee.balance > 0;
    return Card(
      child: ListTile(
        title: Text(fee.term?.name ?? 'Term'),
        subtitle: Text(
          '${FeesScreen._currency.format(fee.amountPaid)} paid of ${FeesScreen._currency.format(fee.totalDue)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusChip.feeStatus(fee.status),
            if (canPay) ...[
              const SizedBox(height: 6),
              Text(FeesScreen._currency.format(fee.balance),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ],
        ),
        onTap: canPay
            ? () => context.push(
                  '/children/$studentId/fees/${fee.id}/pay',
                  extra: fee.balance,
                )
            : null,
      ),
    );
  }
}
