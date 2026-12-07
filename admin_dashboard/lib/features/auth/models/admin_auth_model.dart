class AdminModel {
  final int id;
  final String fullName;

  const AdminModel({required this.id, required this.fullName});

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'] as int,
      fullName: json['fullName'] as String,
    );
  }
}

class AdminAuthModel {
  final String token;
  final AdminModel admin;
  final String message;

  const AdminAuthModel({
    required this.token,
    required this.admin,
    required this.message,
  });

  factory AdminAuthModel.fromJson(Map<String, dynamic> json) {
    return AdminAuthModel(
      token: json['token'] as String,
      admin: AdminModel.fromJson(json['admin'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}
