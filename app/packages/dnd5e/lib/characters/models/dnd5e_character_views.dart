import 'package:opentrpg_core/core/characters/models.dart';

import '../../i18n/glossary.dart';
import '../data/companion_models.dart';
import '../data/entity_models.dart';
import '../data/item_enhancement_models.dart';
import 'character_choices.dart';
import 'character_class.dart';
import 'character_resource.dart';
import 'character_sheet.dart';
import 'combat_summary.dart';
import 'dnd5e_character.dart';
import 'json_support.dart';
import 'sheet_enums.dart';
import 'sheet_stats.dart';
import 'spell_preparation.dart';

extension Dnd5eCharacterDetail on CharacterDetail {
  Dnd5eCharacter get dnd5e => Dnd5eCharacter.fromDetail(this);
  String? get raceIndex => dnd5e.raceIndex;
  String? get raceName => dnd5e.raceName;
  String? get subraceIndex => dnd5e.subraceIndex;
  String? get subraceName => dnd5e.subraceName;
  String? get backgroundIndex => dnd5e.backgroundIndex;
  String? get backgroundName => dnd5e.backgroundName;
  String? get alignment => dnd5e.alignment;
  bool get applyRacialBonuses => dnd5e.applyRacialBonuses;
  int? get heightInches => dnd5e.heightInches;
  int? get weightPounds => dnd5e.weightPounds;
  HpMode get hpMode => dnd5e.hpMode;
  Map<String, int> get baseAbilities => dnd5e.baseAbilities;
  int get hitPointsCurrent => dnd5e.hitPointsCurrent;
  int get temporaryHitPoints => dnd5e.temporaryHitPoints;
  int get deathSaveSuccesses => dnd5e.deathSaveSuccesses;
  int get deathSaveFailures => dnd5e.deathSaveFailures;
  bool get isDead => dnd5e.isDead;
  int get exhaustionLevel => dnd5e.exhaustionLevel;
  List<CharacterCondition> get conditions => dnd5e.conditions;
  String? get concentratingOnSpellIndex => dnd5e.concentratingOnSpellIndex;
  bool get inspiration => dnd5e.inspiration;
  int get inspirationPoints => dnd5e.inspirationPoints;
  int get inspirationMax => dnd5e.inspirationMax;
  Map<String, int> get hitDiceUsed => dnd5e.hitDiceUsed;
  List<CharacterClass> get classes => dnd5e.classes;
  List<CharacterProficiency> get proficiencies => dnd5e.proficiencies;
  List<CharacterSpell> get spells => dnd5e.spells;
  List<CharacterOverride> get overrides => dnd5e.overrides;
  List<CharacterResource> get resources => dnd5e.resources;
  List<SpellSlot> get spellSlots => dnd5e.spellSlots;
  CombatSummary get combat => dnd5e.combat;
  CharacterSheet get sheet => dnd5e.sheet;
  int? get pendingLevelUpTo => dnd5e.pendingLevelUpTo;
  bool get spellPreparationPending => dnd5e.spellPreparationPending;
  SpellPreparationReason? get spellPreparationReason => dnd5e.spellPreparationReason;
  List<InvalidChoice> get invalidChoices => dnd5e.invalidChoices;
  bool get restRollsPending => dnd5e.restRollsPending;
  List<CharacterChoice> get choices => dnd5e.choices;
  List<CharacterFeat> get feats => dnd5e.feats;
  List<CharacterFeature> get features => dnd5e.features;
  List<CharacterOptionCost> get optionCosts => dnd5e.optionCosts;
  CharacterCompanion? get companion => dnd5e.companion;
  List<CharacterCompanion> get companions => dnd5e.companions;
  CompanionFeature? get companionFeature => dnd5e.companionFeature;
  bool get companionPending => dnd5e.companionPending;
  List<CharacterItemEnhancement> get itemEnhancements => dnd5e.itemEnhancements;
  ItemEnhancementFeature? get itemEnhancementFeature => dnd5e.itemEnhancementFeature;
  List<CharacterGraft> get grafts => dnd5e.grafts;
  List<CharacterEntity> get entities => dnd5e.entities;
  List<EntityGrant> get entityGrants => dnd5e.entityGrants;
  EntityOccupancy? get occupancy => dnd5e.occupancy;
  bool get raceCatalogMissing => dnd5e.raceCatalogMissing;
  bool get backgroundCatalogMissing => dnd5e.backgroundCatalogMissing;
  bool get catalogMissing => dnd5e.catalogMissing;
  CharacterOptionCost? optionCost(String index) => dnd5e.optionCost(index);
  List<MissingContent> get missingContent => dnd5e.missingContent;
  int get totalLevel => dnd5e.totalLevel;
  CharacterOverride? overrideOf(String field) => dnd5e.overrideOf(field);
  String get personalityTraits => jsonStr(raw['personalityTraits']);
  String get ideals => jsonStr(raw['ideals']);
  String get bonds => jsonStr(raw['bonds']);
  String get flaws => jsonStr(raw['flaws']);
  String get backgroundDetail => jsonStr(raw['backgroundDetail']);
  bool get hasPersonality =>
      [personalityTraits, ideals, bonds, flaws, backgroundDetail].any((t) => t.trim().isNotEmpty);
}

class Dnd5eRosterLine {
  const Dnd5eRosterLine({
    this.raceName,
    this.raceIndex,
    this.classes = const [],
    this.level = 0,
    this.hitPointsCurrent,
    this.hitPointsMax,
  });
  factory Dnd5eRosterLine.fromJson(Map<String, dynamic> json) {
    final classes = jsonObjects(json['classes'], CharacterClass.fromJson);
    return Dnd5eRosterLine(
      raceName: jsonStrOrNull(json['raceName']),
      raceIndex: jsonStrOrNull(json['raceIndex']),
      classes: classes,
      level: jsonInt(json['level']) ?? classes.fold<int>(0, (sum, c) => sum + c.level),
      hitPointsCurrent: jsonInt(json['hitPointsCurrent']),
      hitPointsMax: jsonInt(json['hitPointsMax']),
    );
  }
  static final _cache = Expando<Dnd5eRosterLine>('dnd5eRoster');
  static Dnd5eRosterLine of(CharacterSummary summary) =>
      _cache[summary] ??= Dnd5eRosterLine.fromJson(summary.raw);
  final String? raceName;
  final String? raceIndex;
  final List<CharacterClass> classes;
  final int level;
  String? get raceLabel => raceName == null && raceIndex == null
      ? null
      : localizedTerm(GlossaryGroup.races, raceName ?? '', index: raceIndex, capitalize: true);
  final int? hitPointsCurrent;
  final int? hitPointsMax;
}

extension Dnd5eCharacterSummary on CharacterSummary {
  Dnd5eRosterLine get dnd5e => Dnd5eRosterLine.of(this);
  String? get raceName => dnd5e.raceName;
  List<CharacterClass> get classes => dnd5e.classes;
  int get level => dnd5e.level;
  int? get hitPointsCurrent => dnd5e.hitPointsCurrent;
  int? get hitPointsMax => dnd5e.hitPointsMax;
}
