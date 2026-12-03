import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'beast_json.dart';
import 'beast_models.dart';

class Beast extends BeastSummary {
  const Beast({
    required super.index,
    required super.name,
    super.size,
    super.challengeRating,
    super.challengeRatingText,
    super.armorClass,
    super.hitPoints,
    super.speeds,
    super.speedTags,
    super.type,
    super.source,
    super.language,
    super.original,
    this.subtype,
    this.reactions = const [],
    this.legendaryActions = const [],
    this.alignment = '',
    this.xp = 0,
    this.proficiencyBonus = 2,
    this.armorClassType,
    this.hitDice = '',
    this.hitPointsRoll,
    this.abilities = const {},
    this.savingThrows = const {},
    this.skills = const {},
    this.senses = const {},
    this.passivePerception = 10,
    this.languages = '',
    this.damageVulnerabilities = const [],
    this.damageResistances = const [],
    this.damageImmunities = const [],
    this.conditionImmunities = const [],
    this.traits = const [],
    this.actions = const [],
    this.description,
    this.provenance,
  });

  factory Beast.fromJson(Map<String, dynamic> json) {
    final summary = BeastSummary.fromJson(json);
    return Beast(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      name: summary.name,
      size: summary.size,
      challengeRating: summary.challengeRating,
      challengeRatingText: summary.challengeRatingText,
      armorClass: summary.armorClass,
      hitPoints: summary.hitPoints,
      speeds: summary.speeds,
      speedTags: summary.speedTags,
      type: summary.type,
      source: summary.source,
      language: summary.language,
      original: summary.original,
      subtype: beastStrOrNull(json['subtype']),
      reactions: beastObjects(json['reactions'], BeastAction.fromJson),
      legendaryActions: beastObjects(json['legendaryActions'], BeastAction.fromJson),
      alignment: beastStr(json['alignment']),
      xp: beastInt(json['xp']) ?? 0,
      proficiencyBonus: beastInt(json['proficiencyBonus']) ?? 2,
      armorClassType: beastStrOrNull(json['armorClassType']),
      hitDice: beastStr(json['hitDice']),
      hitPointsRoll: beastStrOrNull(json['hitPointsRoll']),
      abilities: beastIntMap(json['abilities']),
      savingThrows: beastIntMap(json['savingThrows']),
      skills: beastIntMap(json['skills']),
      senses: {
        for (final e in beastMap(json['senses']).entries)
          if (e.value != null) e.key: '${e.value}',
      },
      passivePerception: beastInt(json['passivePerception']) ?? 10,
      languages: beastStr(json['languages']),
      damageVulnerabilities: beastStrList(json['damageVulnerabilities']),
      damageResistances: beastStrList(json['damageResistances']),
      damageImmunities: beastStrList(json['damageImmunities']),
      conditionImmunities: beastStrList(json['conditionImmunities']),
      traits: beastObjects(json['traits'], BeastTrait.fromJson),
      actions: beastObjects(json['actions'], BeastAction.fromJson),
      description: beastStrOrNull(json['description']),
    );
  }

  final String? subtype;
  final List<BeastAction> reactions;
  final List<BeastAction> legendaryActions;
  final String alignment;
  final int xp;
  final int proficiencyBonus;
  final String? armorClassType;
  final String hitDice;
  final String? hitPointsRoll;

  final Map<String, int> abilities;
  final Map<String, int> savingThrows;

  final Map<String, int> skills;
  final Map<String, String> senses;
  final int passivePerception;
  final String languages;
  final List<String> damageVulnerabilities;
  final List<String> damageResistances;
  final List<String> damageImmunities;
  final List<String> conditionImmunities;
  final List<BeastTrait> traits;
  final List<BeastAction> actions;
  final String? description;

  final CatalogProvenance? provenance;
}

typedef WildShapeLimits = ({double maxCr, bool fly, bool swim});

typedef BeastQuery = ({double? maxCr, bool? fly, bool? swim});
