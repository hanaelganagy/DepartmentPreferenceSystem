class CollegeModel {
  final int id;
  final String name;
  final String code;
  final int status;

  CollegeModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
  });

  factory CollegeModel.fromJson(Map<String, dynamic> json) {
    return CollegeModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      status: json['status'],
    );
  }

  bool get isActive => status == 1;
}
