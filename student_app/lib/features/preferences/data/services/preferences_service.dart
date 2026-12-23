import 'package:student_app/core/networking/apiservice.dart';

class PreferencesService {
  final ApiService _apiService;

  PreferencesService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();
  // Save Draft
  Future<void> saveDraft(List<int> departmentIds) async {
    await _apiService.post(
      'Preferences/draft',
      data: {'departmentIds': departmentIds},
      requiresAuth: true,
    );
  }

  // Get Saved Draft

  Future<dynamic> getDraft() async {
    return await _apiService.get('Preferences/draft', requiresAuth: true);
  }

  // Confirm Preferences
  Future<dynamic> confirmPreferences(List<int> departmentIds) async {
    return await _apiService.post(
      'Preferences/confirm',
      data: {'departmentIds': departmentIds},
      requiresAuth: true,
    );
  }

  // Get Confirmed Preferences
  Future<dynamic> getMyPreferences() async {
    return await _apiService.get('Preferences/me', requiresAuth: true);
  }

  // Update Confirmed Preferences
  Future<dynamic> updateMyPreferences(List<int> departmentIds) async {
    return await _apiService.put(
      'Preferences/me/edit',
      data: {'departmentIds': departmentIds},
      requiresAuth: true,
    );
  }
}
