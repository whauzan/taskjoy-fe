class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://taskjoy-be.fly.dev',
  );
}
