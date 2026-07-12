import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/feature_flags.dart';
import '../observability/logger.dart';
import 'push_constants.dart';

const AndroidNotificationChannel prochatAndroidNotificationChannel =
    AndroidNotificationChannel(
  NotificationChannels.androidChannelId,
  NotificationChannels.androidChannelName,
  description: NotificationChannels.androidChannelDescription,
  importance: Importance.max,
  bypassDnd: kEnableNotificationDndBypass,
);

const _kGroupKey = NotificationChannels.groupKey;
const _kSummaryId = 0;
const _kMaxTrayMsgs = 5;
const _kBufferPrefPrefix = 'prochat_notif_buffer_';

final _trayPlugin = FlutterLocalNotificationsPlugin();

// In-memory buffer used only in the foreground (main isolate).
final _trayBuffer = <int, List<_TrayMsg>>{};

/// Initializes [_trayPlugin] inside a background isolate.
/// Call this once from [firebaseBackgroundMessageHandler] before
/// [showProchatPushNotification]. No tap callback is registered here —
/// background taps are handled by FirebaseMessaging.onMessageOpenedApp.
Future<void> initLocalNotificationsForBackground() async {
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosInit = DarwinInitializationSettings();
  await _trayPlugin.initialize(
    settings: const InitializationSettings(android: androidInit, iOS: iosInit),
  );
  await _trayPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(prochatAndroidNotificationChannel);
}

class _TrayMsg {
  _TrayMsg({
    required this.sender,
    required this.senderId,
    required this.text,
    required this.at,
    this.senderPhotoPath,
  });

  factory _TrayMsg.fromJson(Map<String, dynamic> json) => _TrayMsg(
        sender: json['sender'] as String,
        senderId: json['senderId'] as String,
        text: json['text'] as String,
        at: DateTime.fromMillisecondsSinceEpoch(json['at'] as int),
        senderPhotoPath: json['senderPhotoPath'] as String?,
      );

  final String sender;
  final String senderId;
  final String text;
  final DateTime at;
  final String? senderPhotoPath;

  Map<String, dynamic> toJson() => {
        'sender': sender,
        'senderId': senderId,
        'text': text,
        'at': at.millisecondsSinceEpoch,
        'senderPhotoPath': senderPhotoPath,
      };
}

// senderId → local temp file path. Avoids re-downloading on every message.
final Map<String, String> _photoPathCache = {};

/// Reads the persisted message buffer for [convKey] from SharedPreferences.
Future<List<_TrayMsg>> _readPersistedBuffer(int convKey) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('$_kBufferPrefPrefix$convKey');
    if (json == null) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => _TrayMsg.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return [];
  }
}

/// Writes [msgs] for [convKey] to SharedPreferences.
Future<void> _writePersistedBuffer(int convKey, List<_TrayMsg> msgs) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_kBufferPrefPrefix$convKey',
      jsonEncode(msgs.map((m) => m.toJson()).toList()),
    );
  } catch (_) {}
}

/// Clears the persisted buffer for [convKey] from SharedPreferences.
Future<void> _clearPersistedBuffer(int convKey) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_kBufferPrefPrefix$convKey');
  } catch (_) {}
}

/// Downloads [photoUrl] to a temp file keyed by [senderId].
/// Returns the file path on success, null on any failure.
Future<String?> _downloadAvatarToTemp(String senderId, String photoUrl) async {
  try {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/notif_avatar_$senderId.jpg');
    if (await file.exists()) {
      final age = DateTime.now().difference((await file.stat()).modified);
      if (age.inHours < 1) return file.path;
    }
    final response = await Dio().get<List<int>>(
      photoUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    if (response.statusCode == 200 && response.data != null) {
      await file.writeAsBytes(response.data!);
      return file.path;
    }
  } catch (_) {}
  return null;
}

String? _parseSenderPhotoUrl(Map<String, dynamic> data) {
  final url = data[PushPayloadKeys.senderPhotoUrl]?.toString();
  return (url?.isNotEmpty ?? false) ? url : null;
}

/// Cancels the plain notification the OS auto-showed from the FCM
/// [notification] field, leaving only our MessagingStyle notification.
/// Only runs on Android — iOS is handled at the APNs level.
Future<void> _cancelOsDuplicate({
  required int ourId,
  required String? fcmTitle,
}) async {
  if (!Platform.isAndroid || fcmTitle == null) return;
  try {
    // Small delay: the OS notification may not be posted yet when our
    // background isolate starts — Firebase and our handler race.
    await Future.delayed(const Duration(milliseconds: 400));
    final androidPlugin = _trayPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;
    final active = await androidPlugin.getActiveNotifications();
    for (final notif in active) {
      if (notif.id != ourId && notif.id != _kSummaryId && notif.title == fcmTitle) {
        await androidPlugin.cancel(id: notif.id!, tag: notif.tag);
      }
    }
  } catch (_) {}
}

bool isProchatPushMessage(RemoteMessage message) {
  final module = (message.data[PushPayloadKeys.module] as String? ?? '').toUpperCase();
  if (module == 'PROCOM' || module == 'PROCHAT') return true;

  final type = (message.data[PushPayloadKeys.type] as String? ?? '').toUpperCase();
  if (type.startsWith('PROCHAT_')) return true;

  if (module.isEmpty) return true;
  return !foreignPushModules.contains(module);
}

int prochatNotificationId(String? conversationId) {
  if (conversationId == null || conversationId.isEmpty) {
    return 'prochat'.hashCode;
  }
  return conversationId.hashCode;
}

/// Clears the tray buffer and cancels the notification for a conversation.
/// Call this when the user opens a thread.
Future<void> clearTrayNotification(String conversationId) async {
  final convKey = int.tryParse(conversationId) ?? conversationId.hashCode;
  _trayBuffer.remove(convKey);
  await _clearPersistedBuffer(convKey);
  await _trayPlugin.cancel(id: prochatNotificationId(conversationId));
  await _updateSummary();
}

Future<void> _updateSummary() async {
  // Count notifications currently visible in the shade — always accurate,
  // never affected by stale SharedPreferences data or dismissed notifications.
  final androidPlugin = _trayPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  final active = androidPlugin == null
      ? 0
      : (await androidPlugin.getActiveNotifications())
          .where((n) => n.id != _kSummaryId)
          .length;

  if (active <= 1) {
    await _trayPlugin.cancel(id: _kSummaryId);
    return;
  }
  await _trayPlugin.show(
    id: _kSummaryId,
    title: 'ProChat',
    body: '$active active conversations',
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        NotificationChannels.androidChannelId,
        NotificationChannels.androidChannelName,
        groupKey: _kGroupKey,
        setAsGroupSummary: true,
        importance: Importance.low,
        priority: Priority.low,
      ),
    ),
  );
}

/// Shows a tray notification for ProChat pushes.
///
/// Uses MessagingStyle in both foreground and background so multiple messages
/// from the same conversation stack inside a single notification (WhatsApp-style).
/// The per-conversation buffer is persisted to SharedPreferences so background
/// isolates can accumulate messages across separate FCM deliveries.
Future<void> showProchatPushNotification(
  RemoteMessage message, {
  bool foreground = false,
}) async {
  if (!isProchatPushMessage(message)) return;

  final data = message.data;

  Logger.debug('''
===== REMOTE MESSAGE =====
messageId: ${message.messageId}
from: ${message.from}
sentTime: ${message.sentTime}
collapseKey: ${message.collapseKey}
category: ${message.category}
threadId: ${message.threadId}
ttl: ${message.ttl}

notification:
  title: ${message.notification?.title}
  body: ${message.notification?.body}

data: ${message.data}
==========================
''');
  final title = data[PushPayloadKeys.title]?.toString() ?? 'ProChat';
  final body = data[PushPayloadKeys.body]?.toString() ?? data[PushPayloadKeys.messagePreview]?.toString() ?? '';

  if (body.isEmpty) return;

  final conversationId = data[PushPayloadKeys.conversationId]?.toString();
  final convKey =
      int.tryParse(conversationId ?? '') ?? (conversationId?.hashCode ?? 0);
  final senderName = data[PushPayloadKeys.senderName]?.toString() ?? title;
  final senderId = data[PushPayloadKeys.senderId]?.toString() ?? senderName;
  final isGroup = senderName.isNotEmpty && senderName != title;

  // Do NOT call _trayPlugin.initialize() here — NotificationService.initialize()
  // already set up the plugin with the onDidReceiveNotificationResponse tap
  // callback. Re-initializing without that callback would overwrite it and
  // silently break tray notification tap-to-navigate.

  // Resolve sender photo — check in-memory cache first, then download.
  String? senderPhotoPath = _photoPathCache[senderId];
  if (senderPhotoPath == null) {
    final photoUrl = _parseSenderPhotoUrl(data);
    if (photoUrl != null) {
      senderPhotoPath = await _downloadAvatarToTemp(senderId, photoUrl);
      if (senderPhotoPath != null) {
        _photoPathCache[senderId] = senderPhotoPath;
      }
    }
  }

  final newMsg = _TrayMsg(
    sender: senderName,
    senderId: senderId,
    text: body,
    at: DateTime.now(),
    senderPhotoPath: senderPhotoPath,
  );

  // Foreground: use in-memory buffer (fast, no I/O on main thread).
  // Background: read from SharedPreferences (persists across isolate restarts).
  List<_TrayMsg> msgs;
  if (foreground) {
    msgs = _trayBuffer[convKey] ?? [];
    msgs.add(newMsg);
    if (msgs.length > _kMaxTrayMsgs) msgs.removeAt(0);
    _trayBuffer[convKey] = msgs;
  } else {
    msgs = await _readPersistedBuffer(convKey);
    msgs.add(newMsg);
    if (msgs.length > _kMaxTrayMsgs) msgs.removeAt(0);
  }

  // Always persist so the summary count is accurate and foreground can
  // read the background buffer when the app resumes.
  await _writePersistedBuffer(convKey, msgs);

  final styleInfo = MessagingStyleInformation(
    const Person(name: 'Me', key: 'me'),
    conversationTitle: title,
    groupConversation: isGroup,
    messages: msgs.map((m) {
      final icon = m.senderPhotoPath != null
          ? BitmapFilePathAndroidIcon(m.senderPhotoPath!)
          : null;
      return Message(
        m.text,
        m.at,
        Person(name: m.sender, key: m.senderId, icon: icon),
      );
    }).toList(),
  );

  final ourId = prochatNotificationId(conversationId);

  await _trayPlugin.show(
    id: ourId,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        prochatAndroidNotificationChannel.id,
        prochatAndroidNotificationChannel.name,
        channelDescription: prochatAndroidNotificationChannel.description,
        importance: Importance.max,
        priority: Priority.high,
        groupKey: _kGroupKey,
        styleInformation: styleInfo,
        channelBypassDnd: kEnableNotificationDndBypass,
      ),
      iOS: DarwinNotificationDetails(
        threadIdentifier: conversationId ?? 'prochat',
        interruptionLevel: kEnableNotificationDndBypass
            ? InterruptionLevel.critical
            : InterruptionLevel.active,
      ),
    ),
    payload: jsonEncode(data),
  );

  // In background, the OS auto-shows a plain notification from the FCM
  // notification field. Cancel it after showing our MessagingStyle one.
  if (!foreground && message.notification != null) {
    await _cancelOsDuplicate(
      ourId: ourId,
      fcmTitle: message.notification!.title,
    );
  }

  await _updateSummary();
}
