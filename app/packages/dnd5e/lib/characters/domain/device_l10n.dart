import 'dart:ui' show Locale, PlatformDispatcher;

import '../../l10n/dnd5e_l10n.dart';

Dnd5eLocalizations deviceDnd5eL10n([Locale? device]) {
  final locale = device ?? PlatformDispatcher.instance.locale;
  final supported = Dnd5eLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );
  return lookupDnd5eLocalizations(supported ? Locale(locale.languageCode) : const Locale('en'));
}
