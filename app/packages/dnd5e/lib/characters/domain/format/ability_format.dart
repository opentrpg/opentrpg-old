import '../../../l10n/dnd5e_l10n.dart';

String abilityAbbreviation(Dnd5eLocalizations l, String key) => switch (key.toLowerCase()) {
  'str' => l.characterFormatAbilityAbbrStr,
  'dex' => l.characterFormatAbilityAbbrDex,
  'con' => l.characterFormatAbilityAbbrCon,
  'int' => l.characterFormatAbilityAbbrInt,
  'wis' => l.characterFormatAbilityAbbrWis,
  'cha' => l.characterFormatAbilityAbbrCha,
  _ => key,
};

String abilityKeyOf(String ability) {
  final text = ability.toLowerCase();
  return text.length <= 3 ? text : text.substring(0, 3);
}

int abilityModifierOf(int score) => ((score - 10) / 2).floor();

String abilityName(Dnd5eLocalizations l, String key) => abilityNameOfKey(l, abilityKeyOf(key));

String abilityNameOfKey(Dnd5eLocalizations l, String key) => switch (key) {
  'str' => l.catalogFormatAbilityStr,
  'dex' => l.catalogFormatAbilityDex,
  'con' => l.catalogFormatAbilityCon,
  'int' => l.catalogFormatAbilityInt,
  'wis' => l.catalogFormatAbilityWis,
  'cha' => l.catalogFormatAbilityCha,
  _ => key,
};
