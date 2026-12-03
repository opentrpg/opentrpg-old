import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _zonesReady = false;

void _ensureZones() {
  if (_zonesReady) return;
  tzdata.initializeTimeZones();
  _zonesReady = true;
}

const commonTimeZones = <String>[
  'Europe/Madrid',
  'Europe/London',
  'Europe/Lisbon',
  'Europe/Paris',
  'Europe/Berlin',
  'Europe/Rome',
  'Atlantic/Canary',
  'America/Argentina/Buenos_Aires',
  'America/Bogota',
  'America/Caracas',
  'America/Santiago',
  'America/Lima',
  'America/Mexico_City',
  'America/New_York',
  'America/Chicago',
  'America/Denver',
  'America/Los_Angeles',
  'America/Sao_Paulo',
  'UTC',
];

bool isKnownTimeZone(String zoneId) {
  _ensureZones();
  try {
    tz.getLocation(zoneId);
    return true;
  } catch (_) {
    return false;
  }
}

tz.TZDateTime _zoned(tz.Location location, DateTime wallClock) => tz.TZDateTime(
  location,
  wallClock.year,
  wallClock.month,
  wallClock.day,
  wallClock.hour,
  wallClock.minute,
);

DateTime? zonedToUtc(String zoneId, DateTime wallClock) {
  _ensureZones();
  try {
    final zoned = _zoned(tz.getLocation(zoneId), wallClock);
    return DateTime.fromMillisecondsSinceEpoch(zoned.millisecondsSinceEpoch, isUtc: true);
  } catch (_) {
    return null;
  }
}

String timeZoneName(String zoneId) => zoneId.split('/').last.replaceAll('_', ' ');

String timeZoneLabel(String zoneId, [DateTime? wallClock]) {
  final name = timeZoneName(zoneId);
  final offset = zoneOffsetLabel(zoneId, wallClock ?? DateTime.now());
  return offset == null || name == 'UTC' ? name : '$name ($offset)';
}

String? zoneOffsetLabel(String zoneId, DateTime wallClock) {
  _ensureZones();
  try {
    final total = _zoned(tz.getLocation(zoneId), wallClock).timeZoneOffset.inMinutes;
    final sign = total < 0 ? '-' : '+';
    final h = total.abs() ~/ 60;
    final m = total.abs() % 60;
    return 'UTC$sign$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
  } catch (_) {
    return null;
  }
}

DateTime utcToWallClock(String zoneId, DateTime utc) {
  _ensureZones();
  try {
    final z = tz.TZDateTime.from(utc, tz.getLocation(zoneId));
    return DateTime(z.year, z.month, z.day, z.hour, z.minute);
  } catch (_) {
    return utc.toLocal();
  }
}
