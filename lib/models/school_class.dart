class SchoolClass {
  final int? id;
  final String? name;

  const SchoolClass({this.id, this.name});

  factory SchoolClass.fromJson(Map<String, dynamic> json) {
    return SchoolClass(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}
