import 'package:admin_dashboard/core/networking/api_service.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

class AllocationRepository {
  final ApiService _apiService;

  AllocationRepository(this._apiService);

  // Run allocation
  Future<AllocationActionResponse> runAllocation() async {
    final response = await _apiService.post('admin/allocation/run');

    return AllocationActionResponse.fromJson(response as Map<String, dynamic>);
  }

  // Get allocation preview
  Future<AllocationPreviewResponse> getPreview() async {
    final response = await _apiService.get('admin/allocation/preview');

    return AllocationPreviewResponse.fromJson(response as Map<String, dynamic>);
  }

  // Get complete allocation results
  Future<AllocationResultsResponse> getResults() async {
    final response = await _apiService.get('admin/allocation/results');

    return AllocationResultsResponse.fromJson(response as Map<String, dynamic>);
  }

  // Publish allocation results
  Future<AllocationActionResponse> publishResults() async {
    final response = await _apiService.post('admin/allocation/publish');

    return AllocationActionResponse.fromJson(response as Map<String, dynamic>);
  }
}
