import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/todo_model.dart';

final todoRemoteDataSourceProvider = Provider<TodoRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TodoRemoteDataSourceImpl(apiClient);
});

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> getTodoById(String id);
  Future<TodoModel> createTodo(String title, String? description);
  Future<TodoModel> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? completed,
  });
  Future<void> deleteTodo(String id);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final ApiClient _apiClient;

  TodoRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<TodoModel>> getTodos() async {
    final response = await _apiClient.get(ApiEndpoints.todos);
    final dataList = response['data'] as List;
    return dataList
        .map((json) => TodoModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TodoModel> getTodoById(String id) async {
    final response = await _apiClient.get(ApiEndpoints.todoById(id));
    return TodoModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<TodoModel> createTodo(String title, String? description) async {
    final response = await _apiClient.post(
      ApiEndpoints.todos,
      data: {
        'title': title,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
    );
    return TodoModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<TodoModel> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? completed,
  }) async {
    final data = <String, dynamic>{};
    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (completed != null) data['completed'] = completed;

    final response = await _apiClient.patch(
      ApiEndpoints.todoById(id),
      data: data,
    );
    return TodoModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _apiClient.delete(ApiEndpoints.todoById(id));
  }
}
