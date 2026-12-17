import 'package:dio/dio.dart';

import 'package:student_app/core/networking/apiservice.dart';
import 'package:student_app/features/allocation_results/models/allocation_result_model.dart';

class AllocationRepository {
  final ApiService _apiService;

  AllocationRepository(this._apiService);

  Future<AllocationResultModel> getMyAllocation() async {
    try {
      final response = await _apiService.get(
        'allocation/me',
        requiresAuth: true,
      );
      return AllocationResultModel.fromJson(response as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const AllocationNotPublishedException();
      }
      rethrow;
    }
  }
}

class AllocationNotPublishedException implements Exception {
  const AllocationNotPublishedException();
}
