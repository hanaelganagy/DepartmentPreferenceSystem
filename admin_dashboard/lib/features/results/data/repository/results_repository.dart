import 'package:admin_dashboard/core/networking/api_service.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

class ResultsRepository {
  final ApiService _apiService;

  ResultsRepository(this._apiService);

  Future<AllocationResultsResponse> getResults() async {
    final response = await _apiService.get('admin/allocation/results');

    return AllocationResultsResponse.fromJson(response as Map<String, dynamic>);
  }
}
