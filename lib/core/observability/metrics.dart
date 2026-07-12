import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Lightweight event + timing tracker.
///
/// Currently logs to console in debug and is a no-op in release.
/// Replace the TODO sections with your analytics SDK
/// (Firebase Analytics, Mixpanel, Amplitude, Datadog RUM, etc.).
///
/// Usage:
///   Metrics.track('message_sent', props: {'type': 'text', 'convId': id});
///   Metrics.startTimer('thread_load');
///   // ... do work ...
///   Metrics.stopTimer('thread_load');
class Metrics {
  Metrics._();

  static final Map<String, DateTime> _timers = {};

  // ── Init ───────────────────────────────────────────────────────────────────

  static Future<void> init() async {
    if (!kDebugMode) {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    }
    if (kDebugMode) {
      debugPrint('[Metrics] initialized (debug — events logged to console)');
    }
  }

  // ── Event tracking ─────────────────────────────────────────────────────────

  /// Track a discrete user or system event.
  ///
  ///   Metrics.track('conversation_opened', props: {'source': 'push_notification'});
  static void track(String event, {Map<String, dynamic>? props}) {
    if (kDebugMode) {
      debugPrint('[Metrics] event: $event ${props ?? ''}');
      return;
    }

    FirebaseAnalytics.instance.logEvent(
      name: event,
      parameters: props?.cast<String, Object>(),
    );
  }

  /// Track a screen view.
  ///
  ///   Metrics.screen('ThreadScreen', props: {'convId': id});
  static void screen(String name, {Map<String, dynamic>? props}) {
    if (kDebugMode) {
      debugPrint('[Metrics] screen: $name ${props ?? ''}');
      return;
    }

    FirebaseAnalytics.instance.logScreenView(
      screenName: name,
      parameters: props?.cast<String, Object>(),
    );
  }

  // ── Timing ─────────────────────────────────────────────────────────────────

  /// Start a named timer.
  static void startTimer(String key) {
    _timers[key] = DateTime.now();
    if (kDebugMode) debugPrint('[Metrics] timer start: $key');
  }

  /// Stop a named timer and log/report the elapsed milliseconds.
  ///
  ///   Metrics.startTimer('ws_reconnect');
  ///   await wsClient.reconnect();
  ///   Metrics.stopTimer('ws_reconnect'); // logs duration
  static void stopTimer(String key, {Map<String, dynamic>? props}) {
    final start = _timers.remove(key);
    if (start == null) return;

    final ms = DateTime.now().difference(start).inMilliseconds;

    if (kDebugMode) {
      debugPrint('[Metrics] timer stop: $key → ${ms}ms ${props ?? ''}');
      return;
    }

    final Map<String, Object> params = {
      'ms': ms,
    };
    if (props != null) {
      params.addAll(props.cast<String, Object>());
    }

    FirebaseAnalytics.instance.logEvent(
      name: '${key}_duration_ms',
      parameters: params,
    );
  }

  // ── User properties ────────────────────────────────────────────────────────

  /// Set persistent user properties (role, org, plan tier, etc.).
  ///
  ///   Metrics.setUserProperties({'org_id': user.orgId, 'role': user.role});
  static void setUserProperties(Map<String, String> properties) {
    if (kDebugMode) {
      debugPrint('[Metrics] user properties: $properties');
      return;
    }

    properties.forEach((k, v) => FirebaseAnalytics.instance.setUserProperty(name: k, value: v));
  }

  /// Clear user properties on logout.
  static void clearUser() {
    if (kDebugMode) {
      debugPrint('[Metrics] user cleared');
      return;
    }
    FirebaseAnalytics.instance.setUserId(id: null);
  }
}