import 'glossary.dart';
import 'spanish_phrases.dart';

String coinLabel(String srdCoin, {String? language}) {
  final key = srdCoin.trim().toLowerCase();
  if (!glossaryCoins.containsKey(key)) return srdCoin;
  return isSpanishGlossary(language) ? glossaryCoins[key]! : key;
}

String get goldCoinLabel => coinLabel('gp');

String formatCoins(
  int copper, {
  Iterable<String> coins = const ['pp', 'gp', 'sp', 'cp'],
  String? language,
}) {
  if (copper == 0) return '0 ${coinLabel('cp', language: language)}';
  final wanted = coins.toSet();
  var rest = copper.abs();
  final parts = <String>[];
  for (final MapEntry(key: coin, value: value) in coinValuesCp.entries) {
    if (!wanted.contains(coin)) continue;
    final amount = rest ~/ value;
    if (amount > 0) parts.add('$amount ${coinLabel(coin, language: language)}');
    rest -= amount * value;
  }
  if (parts.isEmpty) return '0 ${coinLabel('cp', language: language)}';
  return '${copper < 0 ? '-' : ''}${parts.join(' ')}';
}

const _proficiencyGroups = {'all-armor': 'todas las armaduras'};

final _qualifiedPlural = RegExp(r'^(hand|light|heavy)-crossbows$');

String proficiencyLabel(String name, {String? language}) {
  if (!isSpanishGlossary(language)) return name;
  final index = glossaryIndexOf(name);
  final group =
      _proficiencyGroups[index] ??
      glossaryTerm(GlossaryGroup.equipmentCategories, index: index, language: language);
  if (group != null) return group;
  final item = glossaryItems[index];
  if (item != null) return item;
  final qualified = _qualifiedPlural.firstMatch(index);
  final singular = qualified != null
      ? 'crossbow-${qualified[1]}'
      : index.replaceFirstMapped(RegExp(r'^([a-z]+)s(?=-|$)'), (m) => m[1]!);
  final weapon = glossaryItems[singular];
  return weapon == null ? name : spanishPlural(weapon);
}

String proficienciesLabel(Iterable<String> names, {String? language}) =>
    capitalizeFirst(names.map((n) => proficiencyLabel(n, language: language)).join(', '));

String damageWithTypeLabel(String dice, String? type, {String? language}) {
  final text = spacedDice(dice);
  if (type == null || type.trim().isEmpty) return text;
  final spanish = isSpanishGlossary(language);
  final types = type
      .split(RegExp(r'\s*\+\s*'))
      .map(
        (t) => spanish
            ? localizedTerm(GlossaryGroup.damageTypes, t, language: language)
            : t.trim().toLowerCase(),
      )
      .join(' + ');
  return '$text $types';
}

String languageLabel(String name, {String? language}) =>
    localizedTerm(GlossaryGroup.languages, name, language: language);

String schoolLabel(String school, {String? language}) =>
    localizedTerm(GlossaryGroup.magicSchools, school, capitalize: true, language: language);
