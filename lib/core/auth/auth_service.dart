import 'dart:async';

import 'package:dio/dio.dart';

import '../api/api_paths.dart';
import '../config/env.dart';
import '../observability/error_reporter.dart';
import '../observability/logger.dart';
import 'session_manager.dart';

enum AuthStatus { authenticated, unauthenticated, tokenExpired }

class AuthResult {
  final bool    success;
  final String? error;

  const AuthResult._({required this.success, this.error});

  factory AuthResult.ok()             => const AuthResult._(success: true);
  factory AuthResult.fail(String msg) => AuthResult._(success: false, error: msg);
}

/// Reason emitted on [AuthService.onForceLogout] so listeners can
/// show the right message (e.g. "Session expired" vs "Session revoked").
enum ForceLogoutReason { sessionRevoked, tokenMissing }

class ForceLogoutEvent {
  final ForceLogoutReason reason;
  const ForceLogoutEvent(this.reason);
}

class AuthService {
  AuthService(this._session);

  final SessionManager _session;
  Completer<AuthResult>? _activeRefresh;

  // Emits whenever the session is terminated server-side while the app is
  // running — corrupted token, null accessToken on refresh, 401/403 on the
  // refresh endpoint itself (session deleted from DB).
  // Bootstrap listens and navigates to /login.
  final _forceLogoutController = StreamController<ForceLogoutEvent>.broadcast();
  Stream<ForceLogoutEvent> get onForceLogout => _forceLogoutController.stream;

  // Set to true when _performRefresh triggers a force logout.
  // AuthInterceptor reads and resets this to cancel the stale error chain
  // so repositories never see the 401 after a session-revoked redirect.
  bool _forceLogoutTriggered = false;
  bool consumeForceLogoutFlag() {
    final val = _forceLogoutTriggered;
    _forceLogoutTriggered = false;
    return val;
  }

  Future<AuthStatus> get status async {
    final has = await _session.hasSession;
    if (!has) return AuthStatus.unauthenticated;

    final accessExpired  = await _session.isAccessTokenExpired;
    final refreshToken   = await _session.refreshToken;

    if (refreshToken == null) {
      return accessExpired ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    }

    final refreshExpired = await _session.isRefreshTokenExpired;
    if (refreshExpired)  return AuthStatus.unauthenticated;
    if (accessExpired)   return AuthStatus.tokenExpired;

    return AuthStatus.authenticated;
  }

  Future<bool>    get isAuthenticated => status.then((s) => s == AuthStatus.authenticated);
  Future<String?> get currentUserId   => _session.userId;
  Future<String?> get accessToken     => _session.accessToken;

  // ── Token refresh ──────────────────────────────────────────────────────────

  /// Called automatically by [AuthInterceptor] on 401 responses.
  /// Returns fail when no refresh token is stored — the 401 will propagate
  /// and the router guard will redirect to login on the next navigation.
  ///
  /// Concurrent callers share a single in-flight refresh via [_activeRefresh].
  /// This prevents the race condition where multiple 401s each attempt a
  /// refresh independently — the server invalidates the refresh token after the
  /// first use, so all but the first would fail and force a logout.
  Future<AuthResult> refreshToken() async {
    if (_activeRefresh != null) {
      Logger.info('AuthService: refresh already in progress — waiting for result');
      return _activeRefresh!.future;
    }

    _activeRefresh = Completer<AuthResult>();
    try {
      final result = await _performRefresh();
      _activeRefresh!.complete(result);
      return result;
    } catch (e) {
      final result = AuthResult.fail(e.toString());
      _activeRefresh!.complete(result);
      return result;
    } finally {
      _activeRefresh = null;
    }
  }

  Future<AuthResult> _performRefresh() async {
    try {
      final token = await _session.refreshToken;
      if (token == null) return AuthResult.fail('No refresh token — please log in again.');

      final accessToken = await _session.accessToken;

      Logger.info('AuthService: refreshing access token');

      final dio = Dio(BaseOptions(baseUrl: Env.apiBaseUrl));
      final response = await dio.post<Map<String, dynamic>>(
        ApiPaths.refresh,
        options: Options(
          headers: {
            'Cookie': 'refresh_token=$token',
            if (accessToken != null) 'Authorization': 'Bearer $accessToken',
          },
        ),
      );

      final data       = response.data!;
      final newAccess  = data['accessToken'] as String?;
      final newRefresh = data['refreshToken'] as String?;

      Logger.info('AuthService: refresh response keys — ${data.keys.toList()}');

      if (newAccess == null) {
        // Server returned a response but with no accessToken — session was
        // revoked server-side. Clear local session and notify listeners.
        Logger.warning('AuthService: refresh returned null accessToken — revoking session');
        await _session.clearSession();
        _forceLogoutTriggered = true;
        _forceLogoutController.add(const ForceLogoutEvent(ForceLogoutReason.tokenMissing));
        return AuthResult.fail('Session revoked — please log in again.');
      }

      if (newRefresh != null) {
        await _session.saveTokens(accessToken: newAccess, refreshToken: newRefresh);
      } else {
        await _session.saveAccessToken(newAccess);
      }

      Logger.info('AuthService: access token refreshed successfully');
      return AuthResult.ok();
    } catch (e, st) {
      final detail = e is DioException
          ? 'status=${e.response?.statusCode} body=${e.response?.data}'
          : e.toString();
      Logger.error('AuthService: token refresh failed — $detail', st);
      ErrorReporter.capture(e, stackTrace: st, context: 'AuthService.refreshToken');

      // 401 / 403 on the refresh endpoint means the refresh token itself is
      // invalid (session deleted from DB, token rotated, or account suspended).
      // Clear local state and force the user back to login immediately.
      if (e is DioException) {
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) {
          Logger.warning('AuthService: refresh token rejected ($code) — revoking session');
          await _session.clearSession();
          _forceLogoutTriggered = true;
          _forceLogoutController.add(const ForceLogoutEvent(ForceLogoutReason.sessionRevoked));
        }
      }

      return AuthResult.fail(detail);
    }
  }


  Future<void> logout() async {
    try {
      Logger.info('AuthService: logout');
      await _session.clearSession();
      ErrorReporter.clearUser();
    } catch (e, st) {
      Logger.error('AuthService: logout error', st);
      await _session.clearSession();
    }
  }

  void dispose() => _forceLogoutController.close();
}
