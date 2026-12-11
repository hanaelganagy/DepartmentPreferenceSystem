import '../../../core/networking/api_service.dart';
import '../models/department_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/dashboard_capacity_model.dart';

class DashboardRepository {
  final ApiService _apiService;

  DashboardRepository(this._apiService);

  Future<List<DepartmentModel>> getDepartments() async {
    final response = await _apiService.get('Departments');
    return (response as List)
        .map((item) => DepartmentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<DashboardStatsModel> getDashboardStats() async {
    final response = await _apiService.get('Dashboard');
    return DashboardStatsModel.fromJson(response as Map<String, dynamic>);
  }

  Future<DashboardCapacityModel> getDashboardCapacity() async {
    final response = await _apiService.get('Dashboard/Capacity');
    return DashboardCapacityModel.fromJson(response as Map<String, dynamic>);
  }
}
