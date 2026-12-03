import 'package:opentrpg_core/l10n/device_locale.dart';

String? debugGlossaryLanguageOverride;

String glossaryLanguage() => debugGlossaryLanguageOverride ?? deviceLocale().languageCode;

bool isSpanishGlossary(String? language) => (language ?? glossaryLanguage()) == 'es';
