import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos();
  Future<Either<Failure, Todo>> getTodoById(String id);
  Future<Either<Failure, Todo>> createTodo(String title, String? description);
  Future<Either<Failure, Todo>> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? completed,
  });
  Future<Either<Failure, void>> deleteTodo(String id);
}
