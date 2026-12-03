import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import 'palettes.dart';

extension AppPaletteLabel on AppPalette {
  String get label => labelIn(lookupCoreLocalizations(deviceLocale()));

  String get description => descriptionIn(lookupCoreLocalizations(deviceLocale()));

  String labelIn(CoreLocalizations l10n) => switch (this) {
    AppPalette.ember => l10n.paletteEmberName,
    AppPalette.graphite => l10n.paletteGraphiteName,
    AppPalette.gold => l10n.paletteGoldName,
    AppPalette.forest => l10n.paletteForestName,
    AppPalette.arcane => l10n.paletteArcaneName,
    AppPalette.blood => l10n.paletteBloodName,
  };

  String descriptionIn(CoreLocalizations l10n) => switch (this) {
    AppPalette.ember => l10n.paletteEmberDescription,
    AppPalette.graphite => l10n.paletteGraphiteDescription,
    AppPalette.gold => l10n.paletteGoldDescription,
    AppPalette.forest => l10n.paletteForestDescription,
    AppPalette.arcane => l10n.paletteArcaneDescription,
    AppPalette.blood => l10n.paletteBloodDescription,
  };
}
