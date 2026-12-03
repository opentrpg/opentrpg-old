import 'package:opentrpg_core/core/catalog/content_original.dart';

import 'glossary_es/coins.dart';
import 'glossary_es/items.dart';
import 'glossary_es/people.dart';
import 'glossary_es/rules.dart';
import 'glossary_es/world.dart';
import 'glossary_language.dart';
import 'magic_items_glossary.dart';

export 'glossary_es/coins.dart';
export 'glossary_es/features.dart';
export 'glossary_es/items.dart';
export 'glossary_es/people.dart';
export 'glossary_es/rules.dart';
export 'glossary_es/spell_units.dart';
export 'glossary_es/world.dart';
export 'glossary_features.dart';
export 'glossary_labels.dart';
export 'glossary_monsters.dart';
export 'glossary_language.dart';
export 'glossary_spell.dart';
export 'magic_items_glossary.dart';

enum GlossaryGroup {
  classes,
  subclasses,
  races,
  subraces,
  backgrounds,
  damageTypes,
  weaponProperties,
  equipmentCategories,
  items,
  magicItems,
  conditions,
  magicSchools,
  sizes,
  creatureTypes,
  creatureSubtypes,
  languages,
  coins,
  hitPointModes,
}

Map<String, String> glossaryOf(GlossaryGroup group) => switch (group) {
  GlossaryGroup.classes => glossaryClasses,
  GlossaryGroup.subclasses => glossarySubclasses,
  GlossaryGroup.races => glossaryRaces,
  GlossaryGroup.subraces => glossarySubraces,
  GlossaryGroup.backgrounds => glossaryBackgrounds,
  GlossaryGroup.damageTypes => glossaryDamageTypes,
  GlossaryGroup.weaponProperties => glossaryWeaponProperties,
  GlossaryGroup.equipmentCategories => glossaryEquipmentCategories,
  GlossaryGroup.items => glossaryItems,
  GlossaryGroup.magicItems => glossaryMagicItems,
  GlossaryGroup.conditions => glossaryConditions,
  GlossaryGroup.magicSchools => glossaryMagicSchools,
  GlossaryGroup.sizes => glossarySizes,
  GlossaryGroup.creatureTypes => glossaryCreatureTypes,
  GlossaryGroup.creatureSubtypes => glossaryCreatureSubtypes,
  GlossaryGroup.languages => glossaryLanguages,
  GlossaryGroup.coins => glossaryCoins,
  GlossaryGroup.hitPointModes => glossaryHitPointModes,
};

String glossaryIndexOf(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll(RegExp("['’()]"), '')
    .replaceAll(RegExp(r'(?<=\d),(?=\d)'), '')
    .replaceAll(RegExp(r'[\s,]+'), '-')
    .replaceAll(RegExp('-+'), '-');

String? glossaryTerm(GlossaryGroup group, {String? index, String? name, String? language}) {
  if (!isSpanishGlossary(language)) return null;
  final terms = glossaryOf(group);
  if (index != null && index.isNotEmpty) {
    final term = terms[index] ?? terms[glossaryIndexOf(index)];
    if (term != null) return term;
  }
  if (name != null && name.isNotEmpty) return terms[glossaryIndexOf(name)];
  return null;
}

String localizedTerm(
  GlossaryGroup group,
  String name, {
  String? index,
  bool capitalize = false,
  String? language,
}) {
  final term = glossaryTerm(group, index: index, name: name, language: language);
  if (term == null) {
    if (name.isNotEmpty) return name;
    final key = index ?? '';
    return isSpanishGlossary(language) ? key : _titleOfIndex(key);
  }
  return capitalize ? capitalizeFirst(term) : term;
}

bool usesGlossary(String? contentLanguage, {bool translated = false, String? language}) =>
    !translated && contentLanguage != (language ?? glossaryLanguage());

String elementTerm(
  GlossaryGroup group,
  String name, {
  String? index,
  String? contentLanguage,
  ContentOriginal? original,
  bool capitalize = false,
  String? language,
}) => usesGlossary(contentLanguage, translated: original != null, language: language)
    ? localizedTerm(group, name, index: index, capitalize: capitalize, language: language)
    : name;

String _titleOfIndex(String index) =>
    index.split('-').where((w) => w.isNotEmpty).map(capitalizeFirst).join(' ');

String capitalizeFirst(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String foldForSearch(String text) {
  const from = 'áàäâãåéèëêíìïîóòöôõúùüûýÿñç';
  const to = 'aaaaaaeeeeiiiiooooouuuuyync';
  final lower = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char : to[i]);
  }
  return buffer.toString();
}

bool matchesAnyName(Iterable<String> names, String search) {
  final term = foldForSearch(search.trim());
  if (term.isEmpty) return true;
  return names.any((n) => foldForSearch(n).contains(term));
}

List<String> glossaryIndexesMatching(GlossaryGroup group, String search, {String? language}) {
  if (!isSpanishGlossary(language)) return const [];
  final term = foldForSearch(search.trim());
  if (term.length < 2) return const [];
  return [
    for (final entry in glossaryOf(group).entries)
      if (foldForSearch(entry.value).contains(term)) entry.key,
  ];
}

String spacedDice(String dice) =>
    dice.replaceAllMapped(RegExp(r'\s*([+-])\s*(?=\S)'), (m) => ' ${m[1]} ').trim();
