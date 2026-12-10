import 'package:student_app/core/networking/apiservice.dart';

class ApplicationService {
  final ApiService _apiService;

  ApplicationService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<dynamic> getMyApplication() async {
    return await _apiService.get(
      'Preferences/me',
      requiresAuth: true,
    );
  }

  Future<dynamic> getRegistrationStatus() async {
    return await _apiService.get('../status');
  }
}
