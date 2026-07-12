abstract class AppConstants {


  static const int defaultPageSize = 20;
  static const int defaultMaxRetries = 3;
  // ── Onboarding ─────────────────────────────────────────────────────────────
  static const String hasSeenOnboardingKey = 'has_seen_onboarding';

  // ── Token storage keys ─────────────────────────────────────────────────────
  static const String accessTokenKey  = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey       = 'user_id';
  static const String sessionKey      = 'session_data';


  // ── User profile keys ──────────────────────────────────────────────────────
  static const String orgIdKey        = 'org_id';
  static const String userEmailKey    = 'user_email';
  static const String userFullNameKey = 'user_full_name';
  static const String userAvatarKey   = 'user_avatar';
  static const String userRoleKey     = 'user_role';

  // ── Token config ───────────────────────────────────────────────────────────
  static const Duration accessTokenExpiry  = Duration(minutes: 15);
  static const Duration refreshTokenExpiry = Duration(days: 30);
  static const Duration sessionTimeout     = Duration(hours: 24);

  // ── HTTP headers ───────────────────────────────────────────────────────────
  static const String authHeader        = 'Authorization';
  static const String bearerPrefix      = 'Bearer ';
  static const String contentTypeHeader = 'Content-Type';
  static const String acceptHeader      = 'Accept';
  static const String userAgentHeader   = 'User-Agent';
  static const String contentTypeJson   = 'application/json';
  static const String companyIdKey      = 'company_id';
  static const String companiesJsonKey  = 'companies_json';


  // ── API timeouts ───────────────────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration sendTimeout    = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ── Attachment cache ────────────────────────────────────────────────────────
  static const int attachmentCacheMaxMb             = 500;
  static const int attachmentMaxConcurrentDownloads = 3;
  static const int attachmentMaxRetries             = 3;
}