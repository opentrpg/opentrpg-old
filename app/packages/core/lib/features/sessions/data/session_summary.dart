import 'session_enums.dart';
import 'session_parsing.dart';
import 'session_reminder.dart';

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.number,
    required this.title,
    required this.startsAt,
    required this.startsAtLocal,
    required this.status,
    required this.summaryMarkdown,
    this.summaryUpdatedAt,
  });

  factory SessionSummary.fromJson(Map<String, dynamic> json) => SessionSummary(
    id: json['id'] as String,
    number: (json['number'] as num?)?.toInt() ?? 0,
    title: json['title'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String).toUtc(),
    startsAtLocal: json['startsAtLocal'] as String? ?? json['startsAt'] as String,
    status: SessionStatus.fromApi(json['status'] as String?),
    summaryMarkdown: json['summaryMarkdown'] as String? ?? '',
    summaryUpdatedAt: parseSessionDate(json['summaryUpdatedAt']),
  );

  final String id;
  final int number;
  final String title;
  final DateTime startsAt;
  final String startsAtLocal;
  final SessionStatus status;
  final String summaryMarkdown;
  final DateTime? summaryUpdatedAt;

  DateTime get localStart => wallClockOf(startsAtLocal, startsAt);
}
