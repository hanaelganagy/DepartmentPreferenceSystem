import 'package:jwt_decoder/jwt_decoder.dart';
import 'token_storage.dart';
import 'student_storage.dart';

class SessionService {
  static Future<bool> isLoggedIn() async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null || token.trim().isEmpty) return false;
      if (JwtDecoder.isExpired(token)) {
        await TokenStorage.deleteToken();
        await StudentStorage.deleteStudent();
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<String?> getEmailFromToken() async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null || token.isEmpty) return null;
      final decoded = JwtDecoder.decode(token);
      return decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress']
          as String?;
    } catch (_) {
      return null;
    }
  }

  static Future<void> logout() async {
    await TokenStorage.deleteToken();
    await StudentStorage.deleteStudent();
  }
}
