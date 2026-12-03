import 'package:opentrpg_core/core/ui/breakdown.dart';

import '../../catalog/data/beast_json.dart' show beastSpeedMap, beastSpeedTags;
import 'json_support.dart';
import 'sheet_stats.dart';
import 'sheet_triggers.dart';
import 'spellcasting.dart';

class BreathWeapon {
  const BreathWeapon({
    required this.name,
    this.source = '',
    this.damageType = '',
    this.dice = '',
    this.saveAbility = '',
    this.area = '',
    this.dc = 0,
  });
  factory BreathWeapon.fromJson(Map<String, dynamic> json) => BreathWeapon(
    name: jsonStr(json['name']),
    source: jsonStr(json['source']),
    damageType: jsonStr(json['damageType']),
    dice: jsonStr(json['dice']),
    saveAbility: jsonStr(json['saveAbility']),
    area: jsonStr(json['area']),
    dc: jsonInt(json['dc']) ?? 0,
  );
  final String name;
  final String source;
  final String damageType;
  final String dice;
  final String saveAbility;
  final String area;
  final int dc;
}

class CharacterSheet {
  const CharacterSheet({
    this.abilities = const {},
    this.proficiencyBonus = 2,
    this.savingThrows = const {},
    this.skills = const [],
    this.passivePerception = 10,
    this.initiative = 0,
    this.armorClass = 10,
    this.speed = 30,
    this.hitPointsMax = 0,
    this.hitDice = const [],
    this.spellcasting = const [],
    this.overriddenFields = const [],
    this.itemEffects = const [],
    this.breakdowns = const {},
    this.resistances = const [],
    this.breathWeapon,
    this.immunities = const [],
    this.conditionImmunities = const [],
    this.lostSavingThrows = const [],
    this.lostSkills = const [],
    this.classSaveDcs = const [],
    this.passiveInvestigation = 10,
    this.passiveInsight = 10,
    this.abilityMaxScores = const {},
    this.size = '',
    this.sizeSource,
    this.speeds = const {},
    this.speedTags = const {},
    this.deathSaveFailuresToDie = 3,
    this.deathSaveFailuresSource,
    this.recoversAllHitDice = false,
    this.hitDiceRecoverySource,
    this.senses = const {},
    this.attacksPerAction = 1,
    this.attacksPerActionSource,
    this.triggers = const [],
  });
  factory CharacterSheet.fromJson(Map<String, dynamic> json) {
    final abilities = jsonMap(json['abilities']) ?? const {};
    final saves = jsonMap(json['savingThrows']) ?? const {};
    return CharacterSheet(
      abilities: {
        for (final e in abilities.entries)
          if (e.value is Map)
            e.key: AbilityScore.fromJson(Map<String, dynamic>.from(e.value as Map)),
      },
      proficiencyBonus: jsonInt(json['proficiencyBonus']) ?? 2,
      savingThrows: {
        for (final e in saves.entries)
          if (e.value is Map)
            e.key: SavingThrow.fromJson(Map<String, dynamic>.from(e.value as Map)),
      },
      skills: jsonObjects(json['skills'], SheetSkill.fromJson),
      passivePerception: jsonInt(json['passivePerception']) ?? 10,
      initiative: jsonInt(json['initiative']) ?? 0,
      armorClass: jsonInt(json['armorClass']) ?? 10,
      speed: jsonInt(json['speed']) ?? 30,
      hitPointsMax: jsonInt(json['hitPointsMax']) ?? 0,
      hitDice: jsonObjects(json['hitDice'], HitDice.fromJson),
      spellcasting: jsonObjects(json['spellcasting'], Spellcasting.fromJson),
      overriddenFields: [
        for (final f in (json['overriddenFields'] as List? ?? const [])) jsonStr(f),
      ],
      itemEffects: jsonObjects(json['itemEffects'], ItemEffect.fromJson),
      breakdowns: {
        for (final e in (jsonMap(json['breakdowns']) ?? const {}).entries)
          if (e.value is Map) e.key: ValueBreakdown.fromJson(e.value),
      },
      resistances: jsonObjects(json['resistances'], Resistance.fromJson),
      breathWeapon: jsonMap(json['breathWeapon']) == null
          ? null
          : BreathWeapon.fromJson(jsonMap(json['breathWeapon'])!),
      immunities: jsonObjects(json['immunities'], SheetDefense.fromJson),
      conditionImmunities: jsonObjects(json['conditionImmunities'], SheetDefense.fromJson),
      lostSavingThrows: jsonObjects(json['lostSavingThrows'], SheetDefense.fromJson),
      lostSkills: jsonObjects(json['lostSkills'], SheetDefense.fromJson),
      classSaveDcs: jsonObjects(json['classSaveDcs'], ClassSaveDc.fromJson),
      passiveInvestigation: jsonInt(json['passiveInvestigation']) ?? 10,
      passiveInsight: jsonInt(json['passiveInsight']) ?? 10,
      abilityMaxScores: jsonIntMap(json['abilityMaxScores']),
      size: jsonStr(json['size']),
      sizeSource: jsonStrOrNull(json['sizeSource']),
      speeds: beastSpeedMap(json['speeds']),
      speedTags: beastSpeedTags(json['speeds']),
      deathSaveFailuresToDie: jsonInt(json['deathSaveFailuresToDie']) ?? 3,
      deathSaveFailuresSource: jsonStrOrNull(json['deathSaveFailuresSource']),
      recoversAllHitDice: json['recoversAllHitDice'] == true,
      hitDiceRecoverySource: jsonStrOrNull(json['hitDiceRecoverySource']),
      senses: sheetSenses(json['senses']),
      attacksPerAction: jsonInt(json['attacksPerAction']) ?? 1,
      attacksPerActionSource: jsonStrOrNull(json['attacksPerActionSource']),
      triggers: jsonObjects(json['triggers'], SheetTrigger.fromJson),
    );
  }
  final Map<String, AbilityScore> abilities;
  final int proficiencyBonus;
  final Map<String, SavingThrow> savingThrows;
  final List<SheetSkill> skills;
  final int passivePerception;
  final int initiative;
  final int armorClass;
  final int speed;
  final int hitPointsMax;
  final List<HitDice> hitDice;
  final List<Spellcasting> spellcasting;
  final List<String> overriddenFields;
  final List<ItemEffect> itemEffects;
  final Map<String, ValueBreakdown> breakdowns;
  final List<Resistance> resistances;
  final BreathWeapon? breathWeapon;
  final List<SheetDefense> immunities;
  final List<SheetDefense> conditionImmunities;
  final List<SheetDefense> lostSavingThrows;
  final List<SheetDefense> lostSkills;
  final List<ClassSaveDc> classSaveDcs;
  final int passiveInvestigation;
  final int passiveInsight;
  final Map<String, int> abilityMaxScores;
  final String size;
  final String? sizeSource;
  final Map<String, int> speeds;
  final Map<String, List<String>> speedTags;
  final int deathSaveFailuresToDie;
  final String? deathSaveFailuresSource;
  final bool recoversAllHitDice;
  final String? hitDiceRecoverySource;
  final Map<String, SheetSense> senses;
  final int attacksPerAction;
  final String? attacksPerActionSource;
  final List<SheetTrigger> triggers;
  int abilityMax(String key) => abilityMaxScores[key] ?? 20;
  ValueBreakdown? breakdown(String key) => breakdowns[key];
  AbilityScore ability(String key) => abilities[key] ?? const AbilityScore(score: 10, modifier: 0);
  bool isOverridden(String field) => overriddenFields.contains(field);
}
