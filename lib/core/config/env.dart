class Env {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://www.101101.space',
  );
  static const String appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
}
