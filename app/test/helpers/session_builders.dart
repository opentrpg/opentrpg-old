import 'package:opentrpg_core/features/sessions/data/models.dart';

final sessionsTestNow = DateTime.utc(2026, 10, 5, 12);

Session makeSession({
  String id = 's1',
  int number = 1,
  String title = 'El Valle Oscuro',
  DateTime? startsAt,
  SessionStatus status = SessionStatus.scheduled,
  String campaignId = 'c1',
  String campaignName = 'La Mina Perdida',
  String? location,
  String? notes,
  String? summary,
  int? durationMinutes,
  RsvpStatus? myRsvp,
  List<SessionRsvp> rsvps = const [],
  RsvpCounts counts = const RsvpCounts(pending: 3),
  List<SessionReminder>? reminders,
}) {
  final start = startsAt ?? DateTime.utc(2026, 10, 10, 18);
  final local = start.add(const Duration(hours: 2));
  String two(int n) => n.toString().padLeft(2, '0');
  return Session(
    id: id,
    number: number,
    campaignId: campaignId,
    campaignName: campaignName,
    title: title,
    startsAt: start,
    startsAtLocal:
        '${local.year}-${two(local.month)}-${two(local.day)}T${two(local.hour)}:${two(local.minute)}:00+02:00',
    timeZoneId: 'Europe/Madrid',
    status: status,
    durationMinutes: durationMinutes,
    location: location,
    notes: notes,
    summaryMarkdown: summary,
    summaryUpdatedAt: summary == null ? null : DateTime.utc(2026, 9, 1),
    myRsvp: myRsvp,
    rsvps: rsvps,
    counts: counts,
    reminders: reminders,
  );
}

Session cloneSession(
  Session s, {
  RsvpStatus? myRsvp,
  List<SessionRsvp>? rsvps,
  RsvpCounts? counts,
  List<SessionReminder>? reminders,
  DateTime? startedAt,
}) => Session(
  id: s.id,
  number: s.number,
  campaignId: s.campaignId,
  campaignName: s.campaignName,
  title: s.title,
  startsAt: s.startsAt,
  startsAtLocal: s.startsAtLocal,
  timeZoneId: s.timeZoneId,
  status: s.status,
  durationMinutes: s.durationMinutes,
  location: s.location,
  notes: s.notes,
  summaryMarkdown: s.summaryMarkdown,
  summaryUpdatedAt: s.summaryUpdatedAt,
  myRsvp: myRsvp ?? s.myRsvp,
  rsvps: rsvps ?? s.rsvps,
  counts: counts ?? s.counts,
  reminders: reminders,
  startedAt: startedAt ?? s.startedAt,
);
