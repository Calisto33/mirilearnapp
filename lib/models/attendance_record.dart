enum AttendanceStatus { present, absent, late, excused, unknown }

AttendanceStatus attendanceStatusFrom(String? raw) {
  switch (raw) {
    case 'present':
      return AttendanceStatus.present;
    case 'absent':
      return AttendanceStatus.absent;
    case 'late':
      return AttendanceStatus.late;
    case 'excused':
      return AttendanceStatus.excused;
    default:
      return AttendanceStatus.unknown;
  }
}

class AttendanceRecord {
  final int id;
  final DateTime? date;
  final AttendanceStatus status;
  final String? remarks;

  const AttendanceRecord({
    required this.id,
    this.date,
    required this.status,
    this.remarks,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final dateRaw = json['date'] as String?;
    return AttendanceRecord(
      id: json['id'] as int,
      date: dateRaw != null ? DateTime.tryParse(dateRaw) : null,
      status: attendanceStatusFrom(json['status'] as String?),
      remarks: json['remarks'] as String?,
    );
  }
}
