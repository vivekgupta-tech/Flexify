import 'dart:async';
import 'dart:convert';

import '../config/app_constants.dart';
import '../storage/secure_store.dart';
import '../utils/date_service.dart';

/// Manages the authenticated session — token reads, writes, and expiry checks.
/// [AuthService] is the only caller; nothing else should touch this directly.
class SessionManager {
  SessionManager(this._store);

  final SecureStore _store;

  final _orgChangedController = StreamController<String>.broadcast();
  Stream<String> get onOrgChanged => _orgChangedController.stream;

  // ── Write ──────────────────────────────────────────────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final accessExpiry  = _jwtExpiry(accessToken)
        ?? DateTime.now().add(AppConstants.accessTokenExpiry);
    final refreshExpiry = _jwtExpiry(refreshToken)
        ?? DateTime.now().add(AppConstants.refreshTokenExpiry);

    await Future.wait([
      _store.write(AppConstants.accessTokenKey,  accessToken),
      _store.write(AppConstants.refreshTokenKey, refreshToken),
      _store.write(_expiryKey(AppConstants.accessTokenKey),  DateService.toIso8601(accessExpiry)),
      _store.write(_expiryKey(AppConstants.refreshTokenKey), DateService.toIso8601(refreshExpiry)),
    ]);
  }

  Future<void> saveAccessToken(String token) async {
    final expiry = _jwtExpiry(token) ?? DateTime.now().add(AppConstants.accessTokenExpiry);
    await Future.wait([
      _store.write(AppConstants.accessTokenKey, token),
      _store.write(_expiryKey(AppConstants.accessTokenKey), DateService.toIso8601(expiry)),
    ]);
  }

  /// Persists user profile data so it survives app restarts.
  Future<void> saveUserProfile({
    required String userId,
    required String email,
    required String fullName,
    String? profilePictureUrl,
    String? role,
  }) async {
    await Future.wait([
      _store.write(AppConstants.userIdKey,           userId),
      _store.write(AppConstants.userEmailKey,        email),
      _store.write(AppConstants.userFullNameKey,     fullName),
      if (profilePictureUrl != null)
        _store.write(AppConstants.userAvatarKey,    profilePictureUrl),
      if (role != null)
        _store.write(AppConstants.userRoleKey,      role),
    ]);
  }
  Future<void> saveUserId(String userId) =>
      _store.write(AppConstants.userIdKey, userId);

  // ── Read ───────────────────────────────────────────────────────────────────

  Future<String?> get accessToken  => _store.read(AppConstants.accessTokenKey);
  Future<String?> get refreshToken => _store.read(AppConstants.refreshTokenKey);
  Future<String?> get userId       => _store.read(AppConstants.userIdKey);
  Future<String>  get orgId        async => await _store.read(AppConstants.orgIdKey) ?? '1';

  Future<void> saveCompanyId(String companyId) =>
      _store.write(AppConstants.companyIdKey, companyId);

  Future<String> get companyId async =>
      await _store.read(AppConstants.companyIdKey) ?? '1';

  Future<void> saveCompaniesJson(String json) =>
      _store.write(AppConstants.companiesJsonKey, json);

  Future<String?> get companiesJson =>
      _store.read(AppConstants.companiesJsonKey);

  Future<void> saveOrgId(String orgId) async {
    await _store.write(AppConstants.orgIdKey, orgId);
    _orgChangedController.add(orgId);
  }

  Future<bool> get hasSession => _store.containsKey(AppConstants.accessTokenKey);

  Future<bool> get isAccessTokenExpired async {
    final raw = await _store.read(_expiryKey(AppConstants.accessTokenKey));
    if (raw == null) return true;
    return DateTime.now().isAfter(DateService.parse(raw));
  }

  Future<bool> get isRefreshTokenExpired async {
    final raw = await _store.read(_expiryKey(AppConstants.refreshTokenKey));
    if (raw == null) return true;
    return DateTime.now().isAfter(DateService.parse(raw));
  }

  // ── Clear ──────────────────────────────────────────────────────────────────

  Future<void> clearSession() => _store.deleteAll();

  // ── Helpers ────────────────────────────────────────────────────────────────

  static String _expiryKey(String baseKey) => '${baseKey}_expiry';

  // static String _expiryTimestamp(Duration duration) =>
  //     DateTime.now().add(duration).toIso8601String();

  // Read helpers
  Future<String?> get userEmail    => _store.read(AppConstants.userEmailKey);
  Future<String?> get userFullName => _store.read(AppConstants.userFullNameKey);
  Future<String?> get userAvatar   => _store.read(AppConstants.userAvatarKey);
  Future<String?> get userRole     => _store.read(AppConstants.userRoleKey);

  /// Decode JWT exp claim without a library (base64url → JSON → epoch seconds).
  static DateTime? _jwtExpiry(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      // Pad base64url to a multiple of 4
      final payload = parts[1];
      final normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
      final padded = normalized.padRight((normalized.length + 3) ~/ 4 * 4, '=');
      final decoded  = utf8.decode(base64Decode(padded));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final exp = map['exp'] as int?;
      if (exp == null) return null;
      return DateService.fromEpochSeconds(exp);
    } catch (_) {
      return null;
    }
  }
}