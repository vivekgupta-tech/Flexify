import 'package:intl/intl.dart';

abstract class DateService {
  // ── Parsing ──────────────────────────────────────────────────────────────

  /// Parses an ISO 8601 string (UTC or offset-aware) to a [DateTime].
  /// Returns `null` if [raw] is null or unparseable.
  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Parses an ISO 8601 string. Throws [FormatException] on failure.
  static DateTime parse(String raw) => DateTime.parse(raw);

  /// Converts a Unix epoch (seconds) to [DateTime] in UTC.
  static DateTime fromEpochSeconds(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  /// Converts a Unix epoch (milliseconds) to [DateTime] in UTC.
  static DateTime fromEpochMillis(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

  // ── Serialization ─────────────────────────────────────────────────────────

  /// Returns an ISO 8601 string in UTC, e.g. `"2025-05-22T10:30:00.000Z"`.
  static String toIso8601(DateTime dt) => dt.toUtc().toIso8601String();

  /// Returns `null` for a null input, otherwise delegates to [toIso8601].
  static String? toIso8601OrNull(DateTime? dt) =>
      dt != null ? toIso8601(dt) : null;

  /// Returns a UTC ISO 8601 string with milliseconds stripped,
  /// e.g. `"2025-05-22T10:30:00Z"`. Useful for APIs that reject `.000`.
  static String toIso8601NoMillis(DateTime dt) =>
      toIso8601(dt).replaceFirst(RegExp(r'\.\d+'), '');

  /// Returns Unix epoch in seconds.
  static int toEpochSeconds(DateTime dt) =>
      dt.millisecondsSinceEpoch ~/ 1000;

  /// Returns Unix epoch in milliseconds.
  static int toEpochMillis(DateTime dt) => dt.millisecondsSinceEpoch;

  // ── Display formatting ────────────────────────────────────────────────────

  /// Smart timestamp like WhatsApp: time today, "Yesterday", weekday within
  /// 7 days, or short date otherwise. Uses device local time.
  static String formatConversationTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(local.year, local.month, local.day);

    final dayDiff = today.difference(messageDay).inDays;

    if (dayDiff == 0) {
      return DateFormat.jm().format(local);
    }

    if (dayDiff == 1) {
      return 'Yesterday';
    }

    if (dayDiff < 7) {
      return DateFormat.E().format(local);
    }

    return DateFormat.yMd().format(local);
  }

  /// Human-readable relative label: "just now", "5 min ago", "2 h ago",
  /// "3 days ago", or an absolute short date for anything older than a week.
  static String formatRelative(DateTime dt) {
    final local = dt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat.yMd().format(local);
  }

  /// Time only, e.g. `"10:30 AM"`.
  static String formatTime(DateTime dt) =>
      DateFormat.jm().format(dt.toLocal());

  /// Context-aware last-seen label:
  ///   today    → "Last seen at 10:30 AM"
  ///   yesterday→ "Last seen yesterday at 10:30 AM"
  ///   < 7 days → "Last seen Mon at 10:30 AM"
  ///   older    → "Last seen May 22 at 10:30 AM"
  static String formatLastSeen(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final dayDiff = today.difference(day).inDays;
    final time = DateFormat.jm().format(local);

    if (dayDiff == 0) return 'Last seen at $time';
    if (dayDiff == 1) return 'Last seen yesterday at $time';
    if (dayDiff < 7) return 'Last seen ${DateFormat.E().format(local)} at $time';
    return 'Last seen ${DateFormat.MMMd().format(local)} at $time';
  }

  /// Date only, e.g. `"5/22/2025"`.
  static String formatDate(DateTime dt) =>
      DateFormat.yMd().format(dt.toLocal());

  /// Month and day only, e.g. `"May 22"`.
  static String formatMonthDay(DateTime dt) =>
      DateFormat.MMMd().format(dt.toLocal());

  /// Month, day, and time, e.g. `"May 22, 10:30 AM"`.
  static String formatMonthDayTime(DateTime dt) =>
      DateFormat.MMMd().add_jm().format(dt.toLocal());

  /// Date and time, e.g. `"May 22, 2025, 10:30 AM"`.
  static String formatDateTime(DateTime dt) =>
      DateFormat.yMMMd().add_jm().format(dt.toLocal());

  /// Alias for formatDateTime
  static String formatFull(DateTime dt) => formatDateTime(dt);

  /// Full date, e.g. `"Thursday, May 22, 2025"`.
  static String formatFullDate(DateTime dt) =>
      DateFormat.yMMMMEEEEd().format(dt.toLocal());

  /// Time if [dt] is today, otherwise month + day (e.g. `"May 22"`).
  /// Useful for audit logs and activity feeds.
  static String formatAuditTime(DateTime dt) =>
      isToday(dt) ? formatTime(dt) : formatMonthDay(dt);

  // ── Comparison helpers ────────────────────────────────────────────────────

  /// Whether two [DateTime] values fall on the same calendar day (local time).
  static bool isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  /// Whether [dt] is today in local time.
  static bool isToday(DateTime dt) => isSameDay(dt, DateTime.now());

  /// Whether [dt] was yesterday in local time.
  static bool isYesterday(DateTime dt) =>
      isSameDay(dt, DateTime.now().subtract(const Duration(days: 1)));
}