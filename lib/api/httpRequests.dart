import 'package:dio/dio.dart';
import 'package:repair_man_test/common/secureStorage.dart';

class ApiClient {
  late Dio dio;
  ApiClient._internal(this.dio);

  static Future<ApiClient> create() async {
    final token = await SecureCache.read('token');

    final dio = Dio(
      BaseOptions(
        // ── Update this base URL to point at your backend ──
        baseUrl: 'http://10.0.2.2:3000',
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true));

    return ApiClient._internal(dio);
  }

  /// GET request with optional query parameters.
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    return dio.get(path, queryParameters: queryParams);
  }

  Future<Response> post(String path, {dynamic data}) {
    return dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) {
    return dio.put(path, data: data);
  }

  Future<Response> delete(String path, {dynamic data}) {
    return dio.delete(path, data: data);
  }
}
