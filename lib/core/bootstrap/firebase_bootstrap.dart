import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../observability/logger.dart';
import '../push/background_delivery.dart';
import '../push/push_constants.dart';
import '../push/push_notification_presenter.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  // Initialize local notifications plugin in this background isolate.
  await initLocalNotificationsForBackground();

  // Show tray notification while the app is backgrounded / killed.
  await showProchatPushNotification(message);

  // Mark message as delivered so the sender sees double ticks immediately.
  // This runs in a background isolate — no BLoC or DI available here.
  // If messageId is absent from the payload the call is skipped; delivery
  // will still happen via the WS inbox path when the app foregrounds.
  final conversationId = message.data[PushPayloadKeys.conversationId]?.toString();
  final messageId = extractMessageId(message.data);

  if (conversationId != null &&
      conversationId.isNotEmpty &&
      messageId != null) {
    await markDeliveredInBackground(
      conversationId: conversationId,
      messageId: messageId,
    );
  } else {
    Logger.debug(
      '[FCM] Background delivery skipped — '
      'conv=$conversationId msg=$messageId not in payload',
    );
  }

  Logger.debug('[FCM] Background handler done: ${message.messageId}');
}

class FirebaseBootstrap {
  static bool _backgroundHandlerRegistered = false;

  /// Must run before [Firebase.initializeApp] (typically from [main]).
  static void registerBackgroundHandler() {
    if (_backgroundHandlerRegistered) return;
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    _backgroundHandlerRegistered = true;
    Logger.info('[Firebase] Background message handler registered');
  }
}
