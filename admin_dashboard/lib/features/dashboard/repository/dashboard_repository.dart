import '../../../core/networking/api_service.dart';
import '../models/department_model.dart';

class DashboardRepository {
  final ApiService _apiService;

  DashboardRepository(this._apiService);

  Future<List<DepartmentModel>> getDepartments() async {
    final response = await _apiService.get('Departments');

    return (response as List)
        .map((item) => DepartmentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
