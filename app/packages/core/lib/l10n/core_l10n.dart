import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'core_localizations.dart';

export 'core_localizations.dart';

const List<LocalizationsDelegate<dynamic>> coreLocalizationsDelegates = [
  CoreLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension CoreL10nContext on BuildContext {
  CoreLocalizations get l10n {
    final registered = CoreLocalizations.of(this);
    if (registered != null) return registered;
    final locale = Localizations.maybeLocaleOf(this);
    final supported = CoreLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale?.languageCode,
    );
    return lookupCoreLocalizations(supported ? locale! : const Locale('en'));
  }
}
