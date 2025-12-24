import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env.dart';
import '../constants/api_endpoints.dart';
import '../error/exceptions.dart';
import '../storage/secure_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  final storage = ref.watch(secureStorageProvider);
  dio.interceptors.add(AuthInterceptor(storage, dio));
  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
  ));

  return dio;
});

class AuthInterceptor extends Interceptor {
  final SecureStorage _storage;
  final Dio _dio;
  bool _isRefreshing = false;

  AuthInterceptor(this._storage, this._dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for login and register
    final noAuthPaths = [
      ApiEndpoints.login,
      ApiEndpoints.register,
    ];

    if (!noAuthPaths.contains(options.path)) {
      final token = await _storage.getToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          // Retry original request
          final token = await _storage.getToken();
          err.requestOptions.headers['Authorization'] = 'Bearer $token';

          final response = await _dio.fetch(err.requestOptions);
          _isRefreshing = false;
          return handler.resolve(response);
        }
      } catch (_) {
        // Refresh failed - clear storage and let error propagate
        await _storage.clearAll();
      }

      _isRefreshing = false;
    }

    handler.next(err);
  }

  Future<bool> _tryRefreshToken() async {
    try {
      final currentToken = await _storage.getToken();
      if (currentToken == null) return false;

      final response = await _dio.post(
        ApiEndpoints.refresh,
        options: Options(
          headers: {'Authorization': 'Bearer $currentToken'},
        ),
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        await _storage.saveToken(data['token']);
        await _storage.saveTokenExpiry(DateTime.parse(data['expires_at']));
        return true;
      }
    } catch (_) {}

    return false;
  }
}

// API Client wrapper with error handling
final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiClient(dio);
});

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.post(path, data: data);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.patch(path, data: data);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Map<String, dynamic> _handleResponse(Response response) {
    final data = response.data as Map<String, dynamic>;

    if (data['success'] == true) {
      return data;
    }

    final error = data['error'] as Map<String, dynamic>?;
    throw ServerException(
      message: error?['message'] ?? 'Unknown error',
      code: error?['code'],
      details: (error?['details'] as List?)?.cast<String>(),
      statusCode: response.statusCode,
    );
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException('Connection timeout. Please try again.');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;

        if (statusCode == 401) {
          return UnauthorizedException();
        }

        if (data is Map<String, dynamic>) {
          final error = data['error'] as Map<String, dynamic>?;
          return ServerException(
            message: error?['message'] ?? 'Server error',
            code: error?['code'],
            details: (error?['details'] as List?)?.cast<String>(),
            statusCode: statusCode,
          );
        }

        return ServerException(
          message: 'Server error',
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return ServerException(message: 'Request cancelled');

      default:
        if (e.error.toString().contains('SocketException')) {
          return NetworkException();
        }
        return ServerException(message: e.message ?? 'Unknown error');
    }
  }
}
