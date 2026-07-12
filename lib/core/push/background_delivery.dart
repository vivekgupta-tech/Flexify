import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_constants.dart';
import 'push_constants.dart';
import '../config/env.dart';
import '../observability/logger.dart';

/// Marks a single message as delivered from a background Dart isolate.
///
/// Cannot use [sl] or any BLoC — background isolates have no DI container.
/// Reads auth credentials directly from [FlutterSecureStorage] and makes a
/// raw Dio POST. Silently swallows all errors; delivery will be re-attempted
/// when the app foregrounds and the WS inbox update triggers the normal path.
Future<void> markDeliveredInBackground({
  required String conversationId,
  required String messageId,
}) async {
  try {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: AppConstants.accessTokenKey);
    final orgId = await storage.read(key: AppConstants.orgIdKey) ?? '1';

    if (token == null || token.isEmpty) {
      Logger.debug('[BGDelivery] No auth token — skipping delivery mark');
      return;
    }

    final url =
        '${Env.apiBaseUrl}/api/organizations/$orgId/prochat/conversations/$conversationId/messages/$messageId/delivered';

    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    await dio.post<void>(
      url,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    Logger.debug('[BGDelivery] ✓ conv=$conversationId msg=$messageId');
  } catch (e) {
    // Intentionally silent — foreground reconnect will mark delivery later.
    Logger.debug('[BGDelivery] Failed (will retry on foreground): $e');
  }
}

/// Extracts the message ID from FCM data, trying common field names.
/// Returns null if the server did not include a message ID in the payload.
String? extractMessageId(Map<String, dynamic> data) {
  return (data[PushPayloadKeys.messageId] ?? data[PushPayloadKeys.lastMessageId] ?? data[PushPayloadKeys.messageIdAlt])
      ?.toString()
      .takeIf((s) => s.isNotEmpty);
}

extension _StringTakeIf on String {
  String? takeIf(bool Function(String) predicate) =>
      predicate(this) ? this : null;
}
