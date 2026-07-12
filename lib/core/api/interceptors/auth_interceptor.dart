import 'package:dio/dio.dart';

import '../../auth/auth_service.dart';
import '../../config/app_constants.dart';
import '../../observability/logger.dart';
import '../api_paths.dart';

/// Attaches the Bearer token to every outgoing request and handles
/// transparent token refresh on 401 responses.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._auth);

  final AuthService _auth;

  static const _publicPaths = {
    ApiPaths.login,
    ApiPaths.refresh,
    ApiPaths.forgotPassword,
  };

  bool _isPublic(RequestOptions options) =>
      _publicPaths.any((p) => options.path.endsWith(p));

  // ── Attach token ───────────────────────────────────────────────────────────

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token logic for public auth endpoints — login/refresh/forgot-password
    // do not require a Bearer token and must not be blocked by a stale session.
    if (_isPublic(options)) {
      handler.next(options);

      return;
    }

    // Proactively refresh if the access token has already expired locally.
    // This avoids the extra round-trip that a reactive 401 would require.
    final status = await _auth.status;
    if (status == AuthStatus.tokenExpired) {
      Logger.info('AuthInterceptor: token locally expired — refreshing proactively');
      final result = await _auth.refreshToken();
      if (!result.success) {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.unknown,
            message: 'Token refresh failed: ${result.error}',
          ),
        );
        return;
      }
    }

    final token = await _auth.accessToken;
    if (token != null) {
      options.headers[AppConstants.authHeader] =
          '${AppConstants.bearerPrefix}$token';
    }

    handler.next(options);
  }

  // ── Handle 401 — refresh and retry once ───────────────────────────────────

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 || _isPublic(err.requestOptions)) {
      handler.next(err);
      return;
    }

    Logger.warning('AuthInterceptor: 401 received — attempting token refresh');

    final result = await _auth.refreshToken();

    if (!result.success) {
      Logger.error('AuthInterceptor: refresh failed');

      if (_auth.consumeForceLogoutFlag()) {
        // _performRefresh already cleared the session, emitted onForceLogout,
        // and the bootstrap listener has triggered navigation to /login.
        // Cancel this error so it never reaches repositories or blocs —
        // no stale snackbar will appear on the login screen.
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            type: DioExceptionType.cancel,
            message: 'Session revoked — cancelled stale error chain',
          ),
        );
      } else {
        handler.next(err);
      }
      return;
    }

    // Retry original request with new token
    final newToken = await _auth.accessToken;
    final retryOptions = err.requestOptions
      ..headers[AppConstants.authHeader] =
          '${AppConstants.bearerPrefix}$newToken';

    try {
      final dio = Dio();
      final response = await dio.fetch(retryOptions);
      handler.resolve(response);
    } catch (e) {
      handler.next(err);
    }
  }
}