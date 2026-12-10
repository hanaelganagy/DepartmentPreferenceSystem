import '../../../core/networking/api_service.dart';
import '../models/student_model.dart';

class StudentsRepository {
  final ApiService _apiService;

  StudentsRepository(this._apiService);

  Future<List<StudentModel>> getStudents({
    String? search,
    String? status,
  }) async {
    final response = await _apiService.get(
      'admin/students',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );

    final students = response as List;

    return students
        .map(
          (student) => StudentModel.fromJson(student as Map<String, dynamic>),
        )
        .toList();
  }
}
