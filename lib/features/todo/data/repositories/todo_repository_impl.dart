import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_remote_datasource.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final remoteDataSource = ref.watch(todoRemoteDataSourceProvider);
  return TodoRepositoryImpl(remoteDataSource);
});

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource _remoteDataSource;

  TodoRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Todo>>> getTodos() async {
    try {
      final todos = await _remoteDataSource.getTodos();
      return Right(todos);
    } on ServerException catch (e) {
      return Left(
          ServerFailure(message: e.message, code: e.code, details: e.details));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> getTodoById(String id) async {
    try {
      final todo = await _remoteDataSource.getTodoById(id);
      return Right(todo);
    } on ServerException catch (e) {
      return Left(
          ServerFailure(message: e.message, code: e.code, details: e.details));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> createTodo(
      String title, String? description) async {
    try {
      final todo = await _remoteDataSource.createTodo(title, description);
      return Right(todo);
    } on ServerException catch (e) {
      return Left(
          ServerFailure(message: e.message, code: e.code, details: e.details));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? completed,
  }) async {
    try {
      final todo = await _remoteDataSource.updateTodo(
        id,
        title: title,
        description: description,
        completed: completed,
      );
      return Right(todo);
    } on ServerException catch (e) {
      return Left(
          ServerFailure(message: e.message, code: e.code, details: e.details));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTodo(String id) async {
    try {
      await _remoteDataSource.deleteTodo(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(
          ServerFailure(message: e.message, code: e.code, details: e.details));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
