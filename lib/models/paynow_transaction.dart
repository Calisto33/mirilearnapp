import 'json_utils.dart';

enum PaynowStatus { created, sent, paid, cancelled, failed, unknown }

PaynowStatus paynowStatusFrom(String? raw) {
  switch (raw) {
    case 'created':
      return PaynowStatus.created;
    case 'sent':
      return PaynowStatus.sent;
    case 'paid':
      return PaynowStatus.paid;
    case 'cancelled':
      return PaynowStatus.cancelled;
    case 'failed':
      return PaynowStatus.failed;
    default:
      return PaynowStatus.unknown;
  }
}

class PaynowTransaction {
  final int id;
  final PaynowStatus status;
  final double amount;
  final String? channel;
  final bool isPaid;

  const PaynowTransaction({
    required this.id,
    required this.status,
    required this.amount,
    this.channel,
    required this.isPaid,
  });

  factory PaynowTransaction.fromJson(Map<String, dynamic> json) {
    return PaynowTransaction(
      id: json['id'] as int,
      status: paynowStatusFrom(json['status'] as String?),
      amount: toDouble(json['amount']),
      channel: json['channel'] as String?,
      isPaid: json['is_paid'] as bool? ?? false,
    );
  }

  bool get isTerminal =>
      status == PaynowStatus.paid || status == PaynowStatus.cancelled || status == PaynowStatus.failed;
}
