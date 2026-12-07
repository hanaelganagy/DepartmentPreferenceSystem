import '../../../core/networking/api_service.dart';
import '../models/registration_model.dart';

class RegistrationRepository {
  final ApiService _apiService;

  RegistrationRepository(this._apiService);

  Future<RegistrationModel> getStatus() async {
    final response = await _apiService.get('admin/registration/status');

    return RegistrationModel.fromJson(response as Map<String, dynamic>);
  }

  Future<String> closeRegistration() async {
    final response = await _apiService.post('admin/registration/close');

    return response['message'] as String;
  }

  Future<String> reopenRegistration(int days) async {
    final response = await _apiService.post(
      'admin/registration/reopen',
      queryParameters: {'additionalDays': days},
    );

    return response['message'] as String;
  }

  Future<String> createNewBatch(int days) async {
    final response = await _apiService.post(
      'admin/registration/new-batch',
      queryParameters: {'daysDuration': days},
    );

    return response['message'] as String;
  }
}
