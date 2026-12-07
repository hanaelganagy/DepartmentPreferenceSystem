import '../../../core/networking/api_service.dart';
import '../models/admin_auth_model.dart';

class AdminAuthRepository {
  final ApiService _apiService;

  AdminAuthRepository(this._apiService);

  Future<AdminAuthModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      'Admin/login',
      data: {'email': email, 'password': password},
    );

    final auth = AdminAuthModel.fromJson(response as Map<String, dynamic>);

    _apiService.setToken(auth.token);

    return auth;
  }

  void logout() {
    _apiService.clearToken();
  }
}
