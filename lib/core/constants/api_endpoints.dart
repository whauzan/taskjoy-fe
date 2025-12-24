class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/api/v1/auth/register';
  static const String login = '/api/v1/auth/login';
  static const String logout = '/api/v1/auth/logout';
  static const String refresh = '/api/v1/auth/refresh';

  // Todos
  static const String todos = '/api/v1/todos';
  static String todoById(String id) => '/api/v1/todos/$id';

  // Health
  static const String health = '/health';
}
