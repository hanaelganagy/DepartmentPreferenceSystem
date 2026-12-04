import 'package:dio/dio.dart';
import 'package:student_app/core/networking/apiservice.dart';

import '../models/registration_status_model.dart';
import '../models/application_status.dart';

class HomeRepository {
  final ApiService apiService;

  HomeRepository(this.apiService);

  // Get registration status
  Future<RegistrationStatusModel> getRegistrationStatus() async {
    final response = await apiService.get(
      'https://deptpick-api.runasp.net/status',
    );

    return RegistrationStatusModel.fromJson(response as Map<String, dynamic>);
  }

  // Get application status
  Future<ApplicationStatus> getApplicationStatus() async {
    // Check confirmed application
    try {
      await apiService.get('Preferences/me', requiresAuth: true);

      return ApplicationStatus.submitted;
    } on DioException catch (e) {
      if (!_isNotFound(e, 'No confirmed application found.')) {
        rethrow;
      }
    }

    // Check saved draft
    try {
      await apiService.get('Preferences/draft', requiresAuth: true);

      return ApplicationStatus.draftSaved;
    } on DioException catch (e) {
      if (!_isNotFound(e, 'No draft found.')) {
        rethrow;
      }
    }

    // No confirmed application or saved draft
    return ApplicationStatus.notStarted;
  }

  // Check expected 404 response
  bool _isNotFound(DioException exception, String expectedMessage) {
    final response = exception.response;
    final data = response?.data;

    return response?.statusCode == 404 &&
        data is Map &&
        data['message'] == expectedMessage;
  }
}
