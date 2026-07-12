/// Backend stores ProChat push tokens under the PROCOM app scope.
const String prochatPushClientApp = 'PROCOM';

const Set<String> prochatPushTypes = {
  'PROCHAT_MESSAGE',
  'PROCHAT_MENTION',
  'PROCHAT_SECURITY_VERIFICATION',
};

const Set<String> foreignPushModules = {
  'HRM',
  'TASK_MANAGER',
  'CONSTRUCTION',
  'GENERAL',
};

/// Keys used to read fields from FCM push message data payloads.
class PushPayloadKeys {
  PushPayloadKeys._();

  static const conversationId  = 'conversationId';
  static const messageId       = 'messageId';
  static const lastMessageId   = 'lastMessageId';
  static const messageIdAlt    = 'message_id';
  static const senderId        = 'senderId';
  static const senderName      = 'senderName';
  static const senderPhotoUrl  = 'senderPhotoUrl';
  static const title           = 'title';
  static const body            = 'body';
  static const messagePreview  = 'messagePreview';
  static const type            = 'type';
  static const module          = 'module';
}

/// Android notification channel identifiers and display strings.
class NotificationChannels {
  NotificationChannels._();

  static const androidChannelId          = 'prochat_messages_v2';
  static const androidChannelName        = 'ProChat Messages';
  static const androidChannelDescription = 'Notifications for new messages and mentions';
  static const groupKey                  = 'prochat_all';
}
