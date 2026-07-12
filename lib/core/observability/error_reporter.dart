import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Captures and forwards errors to an external crash-reporting service.
///
/// Currently runs in no-op mode — replace the TODO sections with your
/// chosen SDK (Sentry, Firebase Crashlytics, Datadog, etc.).
///
/// Initialization order in bootstrap:
///   1. Logger.init()
///   2. ErrorReporter.init()   ← after logger so init errors are logged
///   3. AppTheme.init()
///   4. setupServiceLocator()
class ErrorReporter {
  ErrorReporter._();

  static bool _initialized = false;

  // ── Init ───────────────────────────────────────────────────────────────────

  static Future<void> init() async {
    if (_initialized) return;

    if (!kDebugMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    }

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details); // keeps default Flutter logging
      capture(
        details.exception,
        stackTrace: details.stack,
        context: 'FlutterError.onError',
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      capture(error, stackTrace: stack, context: 'PlatformDispatcher.onError');
      return true; // handled
    };

    _initialized = true;
  }

  // ── Capture ────────────────────────────────────────────────────────────────

  /// Report a caught exception with optional stack trace and free-form context.
  ///
  /// Usage:
  ///   ErrorReporter.capture(e, stackTrace: st, context: 'ThreadBloc._fetch');
  static void capture(
    Object error, {
    StackTrace? stackTrace,
    String? context,
    Map<String, dynamic>? extras,
  }) {
    if (kDebugMode) {
      // In debug, just print — don't flood a remote service during development
      debugPrint('[ErrorReporter] $error');
      if (context != null) debugPrint('  context : $context');
      if (stackTrace != null) debugPrint('  stack   : $stackTrace');
      return;
    }

    FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: context);
  }

  /// Attach user identity to crash reports after login.
  ///
  /// Usage:
  ///   ErrorReporter.setUser(id: user.id, email: user.email);
  static void setUser({required String id, String? email, String? name}) {
    if (kDebugMode) return;

    FirebaseCrashlytics.instance.setUserIdentifier(id);
  }

  /// Clear user on logout.
  static void clearUser() {
    if (kDebugMode) return;

    FirebaseCrashlytics.instance.setUserIdentifier('');
  }

  /// Add breadcrumb — a trail of events leading up to a crash.
  ///
  /// Usage:
  ///   ErrorReporter.addBreadcrumb('User tapped send', data: {'convId': id});
  static void addBreadcrumb(String message, {Map<String, dynamic>? data}) {
    if (kDebugMode) {
      debugPrint('[ErrorReporter] breadcrumb: $message ${data ?? ''}');
      return;
    }

    FirebaseCrashlytics.instance.log(message);
  }
}