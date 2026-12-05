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

  ApiService() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final requiresAuth = options.extra['requiresAuth'] == true;

            if (requiresAuth) {
              final token = await TokenStorage.getToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            }

            handler.next(options);
          } catch (e) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: e,
                message: 'Unable to access authentication token.',
              ),
            );
          }
        },
      ),
    );
  }

  // GET Request
  Future<dynamic> get(String endpoint, {bool requiresAuth = false}) async {
    final response = await dio.get(
      endpoint,
      options: Options(extra: {'requiresAuth': requiresAuth}),
    );

    return response.data;
  }

  // POST Request
  Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> data,
    bool requiresAuth = false,
  }) async {
    final response = await dio.post(
      endpoint,
      data: data,
      options: Options(extra: {'requiresAuth': requiresAuth}),
    );

    return response.data;
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? data,
    bool requiresAuth = false,
  }) async {
    final response = await dio.put(
      endpoint,
      data: data,
      options: Options(extra: {'requiresAuth': requiresAuth}),
    );

    return response.data;
  }
}
