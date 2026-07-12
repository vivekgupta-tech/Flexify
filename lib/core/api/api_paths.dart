/// All REST endpoint paths.
/// Combine with [Env.apiBaseUrl] — never hard-code full URLs in code.
abstract class ApiPaths {
  // ── Employee ───────────────────────────────────────────────────────────────
  static const String employeesMe = '/api/employees/me';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String login          = '/api/auth/login';
  static const String logout         = '/api/auth/logout';
  static const String refresh        = '/api/auth/refresh';
  static const String forgotPassword = '/api/auth/forgot-password';

  // ── Push notifications ─────────────────────────────────────────────────────
  static const String notificationTokens      = '/api/notification-tokens';
  static const String notificationTokenUpdate = '/api/notification-tokens';
}
