import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../../l10n/core_localizations.dart';
import '../../../l10n/device_locale.dart';

bool _datesReady = false;

void ensureDateSymbols() {
  if (_datesReady) return;
  initializeDateFormatting('en');
  initializeDateFormatting('es');
  _datesReady = true;
}

String _capitalize(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

bool _isSpanish(Locale? locale) => (locale ?? deviceLocale()).languageCode == 'es';

String _tag(Locale? locale) => _isSpanish(locale) ? 'es' : 'en';

DateFormat _format(Locale? locale, String es, DateFormat Function(String tag) en) {
  ensureDateSymbols();
  final tag = _tag(locale);
  return tag == 'es' ? DateFormat(es, tag) : en(tag);
}

String formatShortDateTime(DateTime wallClock, [Locale? locale]) =>
    _format(locale, 'EEE d MMM y · HH:mm', (t) => DateFormat.yMMMEd(t).add_Hm()).format(wallClock);

String formatLongDateTime(DateTime wallClock, [Locale? locale]) => _capitalize(
  _format(
    locale,
    "EEEE d 'de' MMMM 'de' y, HH:mm",
    (t) => DateFormat.yMMMMEEEEd(t).add_Hm(),
  ).format(wallClock),
);

String formatDate(DateTime wallClock, [Locale? locale]) =>
    _format(locale, 'd MMM y', DateFormat.yMMMd).format(wallClock);

String formatMonth(DateTime day, [Locale? locale]) =>
    _capitalize(_format(locale, 'MMMM y', DateFormat.yMMMM).format(day));

String formatNumericDate(DateTime wallClock, [Locale? locale]) =>
    _format(locale, 'dd/MM/yyyy', DateFormat.yMd).format(wallClock);

String formatNumericDateTime(DateTime wallClock, [Locale? locale]) =>
    _format(locale, 'dd/MM/yyyy HH:mm', (t) => DateFormat.yMd(t).add_Hm()).format(wallClock);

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
