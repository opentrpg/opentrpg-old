import 'session_enums.dart';
import 'session_parsing.dart';

class SessionReminder {
  const SessionReminder({
    required this.offsetMinutes,
    required this.sendAt,
    this.sentAt,
    this.failedAt,
  });

  factory SessionReminder.fromJson(Map<String, dynamic> json) => SessionReminder(
    offsetMinutes: (json['offsetMinutes'] as num).toInt(),
    sendAt: DateTime.parse(json['sendAt'] as String),
    sentAt: parseSessionDate(json['sentAt']),
    failedAt: parseSessionDate(json['failedAt']),
  );

  final int offsetMinutes;
  final DateTime sendAt;
  final DateTime? sentAt;
  final DateTime? failedAt;

  ReminderState get state => sentAt != null
      ? ReminderState.sent
      : failedAt != null
      ? ReminderState.failed
      : ReminderState.pending;
}

final _wallClock = RegExp(r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})');

DateTime wallClockOf(String startsAtLocal, DateTime startsAt) {
  final m = _wallClock.firstMatch(startsAtLocal);
  if (m == null) return startsAt.toLocal();
  return DateTime(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
  );
}

const assumedSessionMinutes = 240;
