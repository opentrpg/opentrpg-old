import 'package:flutter/widgets.dart';

import 'dnd5e_localizations.dart';

export 'dnd5e_localizations.dart';

extension Dnd5eL10nContext on BuildContext {
  Dnd5eLocalizations get l5e {
    final registered = Dnd5eLocalizations.of(this);
    if (registered != null) return registered;
    final locale = Localizations.maybeLocaleOf(this);
    final supported = Dnd5eLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale?.languageCode,
    );
    return lookupDnd5eLocalizations(supported ? locale! : const Locale('en'));
  }
}
