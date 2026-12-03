class Department {
  final int id;
  final String code;
  final String name;
  final String collegeName;

  Department({
    required this.id,
    required this.code,
    required this.name,
    required this.collegeName,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      collegeName: json['collegeName'],
    );
  }
}
