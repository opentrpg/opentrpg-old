import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../../l10n/core_localizations.dart';
import '../../../l10n/device_locale.dart';

bool _datesReady = false;

void ensureSpanishDates() {
  if (_datesReady) return;
  initializeDateFormatting('es');
  _datesReady = true;
}

String _capitalize(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

String formatShortDateTime(DateTime wallClock) {
  ensureSpanishDates();
  return DateFormat("EEE d MMM y · HH:mm", 'es').format(wallClock);
}

String formatLongDateTime(DateTime wallClock) {
  ensureSpanishDates();
  return _capitalize(DateFormat("EEEE d 'de' MMMM 'de' y, HH:mm", 'es').format(wallClock));
}

String formatDate(DateTime wallClock) {
  ensureSpanishDates();
  return DateFormat('d MMM y', 'es').format(wallClock);
}

String formatMonth(DateTime day) {
  ensureSpanishDates();
  return _capitalize(DateFormat('MMMM y', 'es').format(day));
}

String formatTime(DateTime wallClock) => DateFormat('HH:mm').format(wallClock);

String formatMinutes(int minutes, [CoreLocalizations? l10n]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  if (minutes < 60) return strings.sessionsMinutes(minutes);
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h >= 48 && m == 0 && h % 24 == 0) return strings.sessionsDays(h ~/ 24);
  return m == 0 ? strings.sessionsHours(h) : strings.sessionsHoursMinutes(h, m);
}

String formatOffsetBefore(int minutes, [CoreLocalizations? l10n]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  return strings.sessionsOffsetBefore(formatMinutes(minutes, strings));
}
