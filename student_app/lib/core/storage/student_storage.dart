import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_app/features/auth/models/student_model.dart';

class StudentStorage {
  static const String _studentKey = 'student_data';
  static const String _emailKey = 'student_email';

  static Future<void> saveStudent(StudentModel student, {String? email}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_studentKey, jsonEncode(student.toJson()));
    if (email != null) {
      await prefs.setString(_emailKey, email.toLowerCase());
    }
  }

  static Future<StudentModel?> getStudent() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_studentKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return StudentModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  static Future<void> deleteStudent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_studentKey);
    await prefs.remove(_emailKey);
  }
}
