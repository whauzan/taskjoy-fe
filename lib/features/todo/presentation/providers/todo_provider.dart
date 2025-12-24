import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';

// Todo list state
class TodoState {
  final List<Todo> todos;
  final bool isLoading;
  final String? errorMessage;

  const TodoState({
    this.todos = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  TodoState copyWith({
    List<Todo>? todos,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  // Computed properties
  List<Todo> get completedTodos => todos.where((t) => t.completed).toList();
  List<Todo> get pendingTodos => todos.where((t) => !t.completed).toList();

  List<Todo> get todayTodos {
    final now = DateTime.now();
    return todos.where((t) {
      return t.createdAt.year == now.year &&
          t.createdAt.month == now.month &&
          t.createdAt.day == now.day;
    }).toList();
  }

  int get completedCount => completedTodos.length;
  int get totalCount => todos.length;

  double get completionPercentage {
    if (totalCount == 0) return 0;
    return (completedCount / totalCount) * 100;
  }
}

class TodoNotifier extends StateNotifier<TodoState> {
  final TodoRepository _repository;

  TodoNotifier(this._repository) : super(const TodoState());

  Future<void> loadTodos() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.getTodos();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (todos) {
        state = state.copyWith(
          isLoading: false,
          todos: todos,
        );
      },
    );
  }

  Future<bool> createTodo(String title, String? description) async {
    final result = await _repository.createTodo(title, description);

    return result.fold(
      (failure) {
        state = state.copyWith(errorMessage: failure.message);
        return false;
      },
      (todo) {
        state = state.copyWith(
          todos: [todo, ...state.todos],
          errorMessage: null,
        );
        return true;
      },
    );
  }

  Future<bool> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? completed,
  }) async {
    // Optimistic update for toggle completion
    if (completed != null) {
      final index = state.todos.indexWhere((t) => t.id == id);
      if (index != -1) {
        final updatedTodos = List<Todo>.from(state.todos);
        updatedTodos[index] = updatedTodos[index].copyWith(completed: completed);
        state = state.copyWith(todos: updatedTodos);
      }
    }

    final result = await _repository.updateTodo(
      id,
      title: title,
      description: description,
      completed: completed,
    );

    return result.fold(
      (failure) {
        // Revert optimistic update on failure
        loadTodos();
        state = state.copyWith(errorMessage: failure.message);
        return false;
      },
      (updatedTodo) {
        final index = state.todos.indexWhere((t) => t.id == id);
        if (index != -1) {
          final updatedTodos = List<Todo>.from(state.todos);
          updatedTodos[index] = updatedTodo;
          state = state.copyWith(todos: updatedTodos, errorMessage: null);
        }
        return true;
      },
    );
  }

  Future<bool> deleteTodo(String id) async {
    // Optimistic delete
    final originalTodos = List<Todo>.from(state.todos);
    state = state.copyWith(
      todos: state.todos.where((t) => t.id != id).toList(),
    );

    final result = await _repository.deleteTodo(id);

    return result.fold(
      (failure) {
        // Revert on failure
        state = state.copyWith(
          todos: originalTodos,
          errorMessage: failure.message,
        );
        return false;
      },
      (_) {
        state = state.copyWith(errorMessage: null);
        return true;
      },
    );
  }

  Future<void> toggleTodoCompletion(String id) async {
    final todo = state.todos.firstWhere((t) => t.id == id);
    await updateTodo(id, completed: !todo.completed);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final todoProvider = StateNotifierProvider<TodoNotifier, TodoState>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return TodoNotifier(repository);
});
