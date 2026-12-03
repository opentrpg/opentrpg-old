import 'dart:ui';

import 'core_localizations.dart';

Locale deviceLocale([Locale? device]) {
  final locale = device ?? PlatformDispatcher.instance.locale;
  final supported = CoreLocalizations.supportedLocales.any(
    (candidate) => candidate.languageCode == locale.languageCode,
  );
  return supported ? Locale(locale.languageCode) : CoreLocalizations.supportedLocales.first;
}
