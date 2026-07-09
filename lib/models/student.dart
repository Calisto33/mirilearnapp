import 'school_class.dart';

class Student {
  final int id;
  final String studentId;
  final String firstName;
  final String lastName;
  final String fullName;
  final SchoolClass? schoolClass;

  const Student({
    required this.id,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.schoolClass,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    final classJson = json['class'] as Map<String, dynamic>?;
    return Student(
      id: json['id'] as int,
      studentId: json['student_id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      fullName: json['full_name'] as String,
      schoolClass: classJson != null ? SchoolClass.fromJson(classJson) : null,
    );
  }
}
