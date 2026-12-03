import 'character_class.dart';
import 'sheet_enums.dart';
import 'sheet_stats.dart';

class SheetPatch {
  const SheetPatch({
    this.name,
    this.raceIndex,
    this.subraceIndex,
    this.backgroundIndex,
    this.alignment,
    this.applyRacialBonuses,
    this.hpMode,
    this.baseAbilities,
    this.abilityScoreMethod,
    this.classes,
    this.proficiencies,
    this.spells,
    this.overrides,
    this.notes,
    this.backstory,
    this.personalityTraits,
    this.ideals,
    this.bonds,
    this.flaws,
    this.backgroundDetail,
    this.copperPieces,
    this.heightInches,
    this.weightPounds,
    this.clear = const {},
  });
  final String? name;
  final String? raceIndex;
  final String? subraceIndex;
  final String? backgroundIndex;
  final String? alignment;
  final bool? applyRacialBonuses;
  final HpMode? hpMode;
  final Map<String, int>? baseAbilities;
  final String? abilityScoreMethod;
  final List<SheetPatchClass>? classes;
  final List<CharacterProficiency>? proficiencies;
  final List<CharacterSpell>? spells;
  final List<CharacterOverride>? overrides;
  final String? notes;
  final String? backstory;
  final String? personalityTraits;
  final String? ideals;
  final String? bonds;
  final String? flaws;
  final String? backgroundDetail;
  final int? copperPieces;
  final int? heightInches;
  final int? weightPounds;
  final Set<String> clear;
  bool get isEmpty => toJson().isEmpty;
  Map<String, dynamic> toJson() => {
    'name': ?name,
    'raceIndex': ?raceIndex,
    'subraceIndex': ?subraceIndex,
    'backgroundIndex': ?backgroundIndex,
    'alignment': ?alignment,
    'applyRacialBonuses': ?applyRacialBonuses,
    'hpMode': ?hpMode?.apiValue,
    if (baseAbilities != null) 'baseAbilities': {for (final k in abilityKeys) k: baseAbilities![k]},
    'abilityScoreMethod': ?abilityScoreMethod,
    if (classes != null) 'classes': [for (final c in classes!) c.toJson()],
    if (proficiencies != null) 'proficiencies': [for (final p in proficiencies!) p.toPatchJson()],
    if (spells != null) 'spells': [for (final s in spells!) s.toPatchJson()],
    if (overrides != null) 'overrides': [for (final o in overrides!) o.toPatchJson()],
    'notes': ?notes,
    'backstory': ?backstory,
    'personalityTraits': ?personalityTraits,
    'ideals': ?ideals,
    'bonds': ?bonds,
    'flaws': ?flaws,
    'backgroundDetail': ?backgroundDetail,
    'copperPieces': ?copperPieces,
    'heightInches': ?heightInches,
    'weightPounds': ?weightPounds,
    for (final key in clear) key: null,
  };
}

class SheetPatchClass {
  const SheetPatchClass({required this.classIndex, this.subclassIndex, required this.level});
  final String classIndex;
  final String? subclassIndex;
  final int level;
  Map<String, dynamic> toJson() => {
    'classIndex': classIndex,
    'subclassIndex': ?subclassIndex,
    'level': level,
  };
}

class CombatPatch {
  const CombatPatch({
    this.hitPointsCurrent,
    this.temporaryHitPoints,
    this.deathSaveSuccesses,
    this.deathSaveFailures,
    this.exhaustionLevel,
    this.conditions,
    this.inspiration,
    this.concentratingOnSpellIndex,
    this.inspirationPoints,
    this.desperationPoints,
  });
  final int? hitPointsCurrent;
  final int? temporaryHitPoints;
  final int? deathSaveSuccesses;
  final int? deathSaveFailures;
  final int? exhaustionLevel;
  final List<CharacterCondition>? conditions;
  final bool? inspiration;
  final int? inspirationPoints;
  final int? desperationPoints;
  final String? concentratingOnSpellIndex;
  bool get isEmpty => toJson().isEmpty;
  Map<String, dynamic> toJson() => {
    'hitPointsCurrent': ?hitPointsCurrent,
    'temporaryHitPoints': ?temporaryHitPoints,
    'deathSaveSuccesses': ?deathSaveSuccesses,
    'deathSaveFailures': ?deathSaveFailures,
    'exhaustionLevel': ?exhaustionLevel,
    if (conditions != null) 'conditions': [for (final c in conditions!) c.toJson()],
    'inspiration': ?inspiration,
    'concentratingOnSpellIndex': ?concentratingOnSpellIndex,
    'inspirationPoints': ?inspirationPoints,
    'desperationPoints': ?desperationPoints,
  };
}
