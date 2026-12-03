import 'package:flutter/widgets.dart';

import 'core_localizations.dart';

export 'core_localizations.dart';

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
