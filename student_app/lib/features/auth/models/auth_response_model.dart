import 'student_model.dart';

class AuthResponseModel {
  final String token;
  final StudentModel student;

  AuthResponseModel({required this.token, required this.student});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'],
      student: StudentModel.fromJson(json['student']),
    );
  }
}
