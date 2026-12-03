import '../data/models.dart';

DateTime dayOf(DateTime wallClock) => DateTime.utc(wallClock.year, wallClock.month, wallClock.day);

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

Map<DateTime, List<Session>> sessionsByDay(Iterable<Session> sessions) {
  final map = <DateTime, List<Session>>{};
  for (final s in sessions) {
    map.putIfAbsent(dayOf(s.localStart), () => []).add(s);
  }
  return map;
}

({List<Session> upcoming, List<Session> past}) splitSessions(
  Iterable<Session> sessions,
  DateTime now,
) {
  final upcoming = <Session>[];
  final past = <Session>[];
  for (final s in sessions) {
    (s.hasEnded(now) ? past : upcoming).add(s);
  }
  upcoming.sort((a, b) => a.startsAt.compareTo(b.startsAt));
  past.sort((a, b) => b.startsAt.compareTo(a.startsAt));
  return (upcoming: upcoming, past: past);
}
