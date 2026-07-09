import 'json_utils.dart';
import 'term.dart';

class StudentFee {
  final int id;
  final Term? term;
  final double totalDue;
  final double amountPaid;
  final double balance;
  final String? status;

  const StudentFee({
    required this.id,
    this.term,
    required this.totalDue,
    required this.amountPaid,
    required this.balance,
    this.status,
  });

  factory StudentFee.fromJson(Map<String, dynamic> json) {
    final termJson = json['term'] as Map<String, dynamic>?;
    return StudentFee(
      id: json['id'] as int,
      term: termJson != null ? Term.fromJson(termJson) : null,
      totalDue: toDouble(json['total_due']),
      amountPaid: toDouble(json['amount_paid']),
      balance: toDouble(json['balance']),
      status: json['status'] as String?,
    );
  }
}
