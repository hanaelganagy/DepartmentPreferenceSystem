import 'package:student_app/core/networking/apiservice.dart';
import '../models/department_model.dart';

class DepartmentService {
  final ApiService _apiService;

  DepartmentService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<Department>> getDepartments() async {
    final response = await _apiService.get('Departments');

    if (response is! List) {
      throw const FormatException(
        'Invalid departments response',
      );
    }

    return response.map((item) {
      return Department.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}
