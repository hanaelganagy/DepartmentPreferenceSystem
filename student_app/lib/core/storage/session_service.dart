import 'package:jwt_decoder/jwt_decoder.dart';
import 'token_storage.dart';

class SessionService {
  // Check if a session exists and has not expired
  static Future<bool> isLoggedIn() async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.trim().isEmpty) {
        return false;
      }

      if (JwtDecoder.isExpired(token)) {
        await TokenStorage.deleteToken();
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Logout
  static Future<void> logout() async {
    await TokenStorage.deleteToken();
  }
}
