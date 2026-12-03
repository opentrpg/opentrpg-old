import 'package:opentrpg_core/l10n/core_localizations.dart';

import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/beast_models.dart';
import '../domain/catalog_format.dart' show rechargeLabel;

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

String? beastUsageLabel(Dnd5eLocalizations l, CoreLocalizations core, BeastUsage? usage) {
  if (usage == null) return null;
  if (usage.rechargeRoll case final roll?) {
    final sides = roll.sides;
    return sides == null || roll.min >= sides
        ? l.catalogBeastUsageRechargeOn(roll.min)
        : l.catalogBeastUsageRechargeRange(roll.min, sides);
  }
  final max = usage.max;
  final recharge = usage.recharge;
  if (max == null || recharge == null) return null;
  return switch (recharge) {
    'Day' => l.catalogBeastUsagePerDay(max),
    'ShortRest' => l.catalogBeastUsageShortRest(max),
    'LongRest' => l.catalogBeastUsageLongRest(max),
    _ => l.catalogBeastUsageOther(max, rechargeLabel(l, core, recharge)),
  };
}

String beastNameWithUsage(
  Dnd5eLocalizations l,
  CoreLocalizations core,
  String name,
  BeastUsage? usage,
) => switch (beastUsageLabel(l, core, usage)) {
  final label? => l.catalogBeastNameWithUsage(name, label),
  null => name,
};

bool creatureMatches(BeastSummary b, String search) => matchesAnyName([
  b.name,
  b.displayName,
  b.originalName,
  b.type,
  creatureTypeLabel(b.type),
], search);

List<BeastSummary> creaturesMatching(
  Iterable<BeastSummary> all,
  String search,
  Iterable<BeastSummary> found,
) {
  final q = search.trim();
  final indexes = {for (final b in found) b.index};
  return [
    for (final b in all)
      if (q.isEmpty || creatureMatches(b, q) || indexes.contains(b.index)) b,
  ];
}
