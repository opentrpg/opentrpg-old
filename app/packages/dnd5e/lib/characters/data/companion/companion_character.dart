import 'package:opentrpg_core/core/ui/breakdown.dart' show ValueBreakdown;

import '../../../catalog/data/beast_json.dart' show beastSpeedMap, beastSpeedTags;
import '../../../catalog/data/beast_usage.dart';
import 'companion_feature.dart';
import 'companion_json.dart';
import 'companion_progress.dart';

export 'companion_progress.dart';

class CompanionDamage {
  const CompanionDamage({required this.dice, this.type});
  factory CompanionDamage.fromJson(Map<String, dynamic> json) =>
      CompanionDamage(dice: companionStr(json['dice']), type: companionStrOrNull(json['type']));
  final String dice;
  final String? type;
}

class CompanionAttack {
  const CompanionAttack({
    required this.name,
    this.description = '',
    this.attackBonus,
    this.attackBreakdown,
    this.damage = const [],
    this.damageBreakdown,
    this.isMultiattack = false,
    this.save,
    this.usage,
  });
  factory CompanionAttack.fromJson(Map<String, dynamic> json) => CompanionAttack(
    name: companionStr(json['name']),
    description: companionStr(json['description']),
    attackBonus: companionInt(json['attackBonus']),
    attackBreakdown: ValueBreakdown.maybeFromJson(json['attackBreakdown']),
    damage: companionObjects(json['damage'], CompanionDamage.fromJson),
    damageBreakdown: ValueBreakdown.maybeFromJson(json['damageBreakdown']),
    isMultiattack: json['isMultiattack'] == true,
    save: companionObject(json['save'], CompanionSave.fromJson),
    usage: BeastUsage.maybeFromJson(json['usage']),
  );
  final String name;
  final String description;
  final int? attackBonus;
  final ValueBreakdown? attackBreakdown;
  final List<CompanionDamage> damage;
  final ValueBreakdown? damageBreakdown;
  final bool isMultiattack;
  final CompanionSave? save;
  final BeastUsage? usage;
  String? get damageExpression =>
      damage.isEmpty ? null : damage.map((d) => d.dice).join('+').replaceAll('+-', '-');
}

class CharacterCompanion {
  const CharacterCompanion({
    required this.id,
    required this.beastIndex,
    required this.beastName,
    required this.name,
    this.size = '',
    this.challengeRatingText = '0',
    this.hitPointsCurrent = 0,
    this.hitPointsMax = 0,
    this.hitPointsMaxOverride,
    this.armorClass = 10,
    this.speeds = const {},
    this.speedTags = const {},
    this.abilities = const {},
    this.savingThrows = const {},
    this.skills = const {},
    this.senses = const {},
    this.passivePerception = 10,
    this.attacks = const [],
    this.breakdowns = const {},
    this.beastMissing = false,
    this.type = 'beast',
    this.features = const [],
    this.ability,
    this.archetype,
    this.abilityBonuses = const {},
    this.hitDiceRolled,
    this.hitDice,
    this.improvements,
  });
  factory CharacterCompanion.fromJson(Map<String, dynamic> json) => CharacterCompanion(
    ability: companionStrOrNull(json['ability']),
    archetype: companionStrOrNull(json['archetype']),
    abilityBonuses: companionIntMap(json['abilityBonuses']),
    hitDiceRolled: companionInt(json['hitDiceRolled']),
    hitDice: companionObject(json['hitDice'], CompanionHitDice.fromJson),
    improvements: companionObject(json['improvements'], CompanionImprovements.fromJson),
    type: companionStr(json['type'], 'beast'),
    features: companionObjects(json['features'], CompanionFeatureText.fromJson),
    id: companionStr(json['id']),
    beastIndex: companionStr(json['beastIndex']),
    beastName: companionStr(json['beastName'], companionStr(json['beastIndex'])),
    name: companionStr(json['name']),
    size: companionStr(json['size']),
    challengeRatingText: companionStr(json['challengeRatingText'], '0'),
    hitPointsCurrent: companionInt(json['hitPointsCurrent']) ?? 0,
    hitPointsMax: companionInt(json['hitPointsMax']) ?? 0,
    hitPointsMaxOverride: companionInt(json['hitPointsMaxOverride']),
    armorClass: companionInt(json['armorClass']) ?? 10,
    speeds: beastSpeedMap(json['speeds']),
    speedTags: beastSpeedTags(json['speeds']),
    abilities: companionIntMap(json['abilities']),
    savingThrows: companionIntMap(json['savingThrows']),
    skills: companionIntMap(json['skills']),
    senses: {
      for (final e in companionMap(json['senses']).entries)
        if (e.value != null) e.key: '${e.value}',
    },
    passivePerception: companionInt(json['passivePerception']) ?? 10,
    attacks: companionObjects(json['attacks'], CompanionAttack.fromJson),
    breakdowns: {
      for (final e in companionMap(json['breakdowns']).entries)
        if (ValueBreakdown.maybeFromJson(e.value) case final ValueBreakdown b) e.key: b,
    },
    beastMissing: json['beastMissing'] == true,
  );
  final String id;
  final String beastIndex;
  final String beastName;
  final String name;
  final String size;
  final String challengeRatingText;
  final int hitPointsCurrent;
  final int hitPointsMax;
  final int? hitPointsMaxOverride;
  final int armorClass;
  final Map<String, int> speeds;
  final Map<String, List<String>> speedTags;
  final Map<String, int> abilities;
  final Map<String, int> savingThrows;
  final Map<String, int> skills;
  final Map<String, String> senses;
  final int passivePerception;
  final List<CompanionAttack> attacks;
  final Map<String, ValueBreakdown> breakdowns;
  final bool beastMissing;
  final String type;
  final List<CompanionFeatureText> features;
  final String? ability;
  final String? archetype;
  final Map<String, int> abilityBonuses;
  final int? hitDiceRolled;
  final CompanionHitDice? hitDice;
  final CompanionImprovements? improvements;
}
