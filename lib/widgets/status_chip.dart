import 'package:flutter/material.dart';

import '../models/attendance_record.dart';
import '../models/paynow_transaction.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  factory StatusChip.attendance(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return const StatusChip(label: 'Present', color: Colors.green);
      case AttendanceStatus.absent:
        return const StatusChip(label: 'Absent', color: Colors.red);
      case AttendanceStatus.late:
        return const StatusChip(label: 'Late', color: Colors.orange);
      case AttendanceStatus.excused:
        return const StatusChip(label: 'Excused', color: Colors.blueGrey);
      case AttendanceStatus.unknown:
        return const StatusChip(label: 'Unknown', color: Colors.grey);
    }
  }

  factory StatusChip.feeStatus(String? status) {
    switch (status) {
      case 'cleared':
        return const StatusChip(label: 'Cleared', color: Colors.green);
      case 'partial':
        return const StatusChip(label: 'Partial', color: Colors.orange);
      case 'pending':
        return const StatusChip(label: 'Pending', color: Colors.red);
      case 'not_assigned':
        return const StatusChip(label: 'Not assigned', color: Colors.grey);
      default:
        return StatusChip(label: status ?? 'Unknown', color: Colors.grey);
    }
  }

  factory StatusChip.paynow(PaynowStatus status) {
    switch (status) {
      case PaynowStatus.paid:
        return const StatusChip(label: 'Paid', color: Colors.green);
      case PaynowStatus.cancelled:
        return const StatusChip(label: 'Cancelled', color: Colors.red);
      case PaynowStatus.failed:
        return const StatusChip(label: 'Failed', color: Colors.red);
      case PaynowStatus.created:
      case PaynowStatus.sent:
        return const StatusChip(label: 'Pending', color: Colors.orange);
      case PaynowStatus.unknown:
        return const StatusChip(label: 'Unknown', color: Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
