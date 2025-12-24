import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRemoteDataSourceImpl(apiClient);
});

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(String email, String password);
  Future<UserModel> register(String email, String password, String name);
  Future<AuthResponseModel> refreshToken();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    return AuthResponseModel.fromJson(
        response['data'] as Map<String, dynamic>);
  }

  @override
  Future<UserModel> register(String email, String password, String name) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: {
        'email': email,
        'password': password,
        'name': name,
      },
    );

    return UserModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<AuthResponseModel> refreshToken() async {
    final response = await _apiClient.post(ApiEndpoints.refresh);
    return AuthResponseModel.fromJson(
        response['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    await _apiClient.post(ApiEndpoints.logout);
  }
}
