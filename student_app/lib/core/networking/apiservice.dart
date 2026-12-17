import 'package:dio/dio.dart';
import 'package:student_app/core/storage/token_storage.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://deptpick-api.runasp.net/api/',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = false,
  }) async {
    if (requiresAuth) {
      await _addToken();
    }
    final response = await dio.get(endpoint, queryParameters: queryParameters);
    return response.data;
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = false,
  }) async {
    if (requiresAuth) {
      await _addToken();
    }
    final response = await dio.post(
      endpoint,
      data: data,
      queryParameters: queryParameters,
    );
    return response.data;
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = false,
  }) async {
    if (requiresAuth) {
      await _addToken();
    }
    final response = await dio.put(
      endpoint,
      data: data,
      queryParameters: queryParameters,
    );
    return response.data;
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = false,
  }) async {
    if (requiresAuth) {
      await _addToken();
    }
    final response = await dio.delete(
      endpoint,
      queryParameters: queryParameters,
    );
    return response.data;
  }

  Future<void> _addToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  void setToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    dio.options.headers.remove('Authorization');
  }
}
