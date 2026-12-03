import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/beast_models.dart';

String creatureTypeLabel(String type) => localizedTerm(GlossaryGroup.creatureTypes, type);

String creatureKindLabel(Beast beast) => beast.subtype == null
    ? creatureTypeLabel(beast.type)
    : '${creatureTypeLabel(beast.type)} (${localizedTerm(GlossaryGroup.creatureSubtypes, beast.subtype!)})';

String signedNumber(int value) => value >= 0 ? '+$value' : '$value';

String abilityShortLabel(Dnd5eLocalizations l, String ability) => switch (ability) {
  'str' => l.catalogBeastAbilityStr,
  'dex' => l.catalogBeastAbilityDex,
  'con' => l.catalogBeastAbilityCon,
  'int' => l.catalogBeastAbilityInt,
  'wis' => l.catalogBeastAbilityWis,
  'cha' => l.catalogBeastAbilityCha,
  _ => ability,
};

String senseLabel(Dnd5eLocalizations l, String sense) => switch (sense) {
  'darkvision' => l.catalogBeastSenseDarkvision,
  'blindsight' => l.catalogBeastSenseBlindsight,
  'tremorsense' => l.catalogBeastSenseTremorsense,
  'truesight' => l.catalogBeastSenseTruesight,
  _ => sense,
};
