import 'json_utils.dart';

class FeeSummary {
  final double balance;
  final DateTime? dueBy;

  const FeeSummary({required this.balance, this.dueBy});

  factory FeeSummary.fromJson(Map<String, dynamic> json) {
    final dueByRaw = json['due_by'] as String?;
    return FeeSummary(
      balance: toDouble(json['balance']),
      dueBy: dueByRaw != null ? DateTime.tryParse(dueByRaw) : null,
    );
  }
}
