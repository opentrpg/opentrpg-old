import 'session_enums.dart';
import 'session_parsing.dart';
import 'session_reminder.dart';
import 'session_rsvp.dart';

class Session {
  const Session({
    required this.id,
    required this.number,
    required this.campaignId,
    required this.campaignName,
    required this.title,
    required this.startsAt,
    required this.startsAtLocal,
    required this.timeZoneId,
    required this.status,
    this.durationMinutes,
    this.location,
    this.notes,
    this.summaryMarkdown,
    this.summaryUpdatedAt,
    this.myRsvp,
    this.rsvps = const [],
    this.counts = const RsvpCounts(),
    this.reminders,
    this.startedAt,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    final startsAt = DateTime.parse(json['startsAt'] as String).toUtc();
    return Session(
      id: json['id'] as String,
      number: (json['number'] as num?)?.toInt() ?? 0,
      campaignId: json['campaignId'] as String,
      campaignName: json['campaignName'] as String? ?? '',
      title: json['title'] as String,
      startsAt: startsAt,
      startsAtLocal: json['startsAtLocal'] as String? ?? json['startsAt'] as String,
      timeZoneId: json['timeZoneId'] as String? ?? 'UTC',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      location: nonEmptyText(json['location']),
      notes: nonEmptyText(json['notes']),
      summaryMarkdown: nonEmptyText(json['summaryMarkdown']),
      summaryUpdatedAt: parseSessionDate(json['summaryUpdatedAt']),
      status: SessionStatus.fromApi(json['status'] as String?),
      myRsvp: RsvpStatus.fromApi(json['myRsvp'] as String?),
      rsvps: [
        for (final r in (json['rsvps'] as List<dynamic>? ?? const []))
          SessionRsvp.fromJson(r as Map<String, dynamic>),
      ],
      counts: RsvpCounts.fromJson(json['counts'] as Map<String, dynamic>?),
      reminders: json['reminders'] == null
          ? null
          : [
              for (final r in json['reminders'] as List<dynamic>)
                SessionReminder.fromJson(r as Map<String, dynamic>),
            ],
      startedAt: parseSessionDate(json['startedAt']),
    );
  }

  final String id;
  final int number;
  final String campaignId;
  final String campaignName;
  final String title;
  final DateTime startsAt;
  final String startsAtLocal;
  final String timeZoneId;
  final int? durationMinutes;
  final String? location;
  final String? notes;
  final String? summaryMarkdown;
  final DateTime? summaryUpdatedAt;
  final SessionStatus status;
  final RsvpStatus? myRsvp;
  final List<SessionRsvp> rsvps;
  final RsvpCounts counts;
  final List<SessionReminder>? reminders;
  final DateTime? startedAt;

  DateTime get localStart => wallClockOf(startsAtLocal, startsAt);

  bool get hasSummary => summaryMarkdown != null;

  bool hasEnded(DateTime now) =>
      startsAt.add(Duration(minutes: durationMinutes ?? assumedSessionMinutes)).isBefore(now);

  String? commentOf(String userId) {
    for (final r in rsvps) {
      if (r.userId == userId) return r.comment;
    }
    return null;
  }
}
