class Term {
  final int? id;
  final String? name;

  const Term({this.id, this.name});

  factory Term.fromJson(Map<String, dynamic> json) {
    return Term(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}
