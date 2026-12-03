import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import 'typography.dart';

extension TitleFontLabel on TitleFont {
  String get label => labelIn(lookupCoreLocalizations(deviceLocale()));

  String labelIn(CoreLocalizations l10n) => switch (this) {
    TitleFont.almendra => 'Almendra',
    TitleFont.cinzel => 'Cinzel',
    TitleFont.imFellEnglish => 'IM Fell English',
    TitleFont.sameAsBody => l10n.titleFontSameAsBody,
  };
}

extension BodyFontLabel on BodyFont {
  String get label => labelIn(lookupCoreLocalizations(deviceLocale()));

  String labelIn(CoreLocalizations l10n) => switch (this) {
    BodyFont.sourceSans3 => 'Source Sans 3',
    BodyFont.atkinsonHyperlegibleNext => 'Atkinson Hyperlegible Next',
    BodyFont.lora => 'Lora',
    BodyFont.system => l10n.bodyFontSystem,
  };
}
