import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final storage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(remoteDataSource, storage);
});

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorage _storage;

  AuthRepositoryImpl(this._remoteDataSource, this._storage);

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    try {
      final authResponse = await _remoteDataSource.login(email, password);

      // Store token and user data
      await _storage.saveToken(authResponse.token);
      await _storage.saveTokenExpiry(authResponse.expiresAt);
      await _storage.saveUserData(jsonEncode(authResponse.user.toJson()));

      return Right(authResponse.user);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        code: e.code,
        details: e.details,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnauthorizedException {
      return const Left(ServerFailure(
        message: 'Invalid email or password',
        code: 'INVALID_CREDENTIALS',
      ));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register(
    String email,
    String password,
    String name,
  ) async {
    try {
      await _remoteDataSource.register(email, password, name);

      // After registration, auto-login
      final loginResult = await login(email, password);

      return loginResult;
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        code: e.code,
        details: e.details,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Call logout API to invalidate token on server
      await _remoteDataSource.logout();
    } catch (_) {
      // Continue with local logout even if API call fails
    }

    try {
      await _storage.clearAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final userJson = await _storage.getUserData();
      if (userJson == null) return const Right(null);

      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      return Right(UserModel.fromJson(userData));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _storage.hasValidToken();
  }
}
