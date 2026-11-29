import 'package:student_app/core/networking/apiservice.dart';
import '../models/auth_response_model.dart';

class AuthRepository {
  final ApiService apiService;

  AuthRepository(this.apiService);

  // Request OTP
  Future<void> requestOtp(String email) async {
    await apiService.post('Auth/request-otp', data: {'email': email});
  }

  // Verify OTP
  Future<AuthResponseModel> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    final response = await apiService.post(
      'Auth/verify-otp',
      data: {'email': email, 'otpCode': otpCode},
    );

    return AuthResponseModel.fromJson(response);
  }
}
