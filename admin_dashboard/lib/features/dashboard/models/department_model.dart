class DepartmentModel {
  final int id;
  final String code;
  final String name;
  final String collegeName;

  const DepartmentModel({
    required this.id,
    required this.code,
    required this.name,
    required this.collegeName,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      collegeName: json['collegeName'] as String,
    );
  }
}
