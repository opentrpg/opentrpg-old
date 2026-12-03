import 'package:opentrpg_core/core/characters/models.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/companion_models.dart';
import '../data/entity_models.dart';
import '../data/item_enhancement_models.dart';
import 'character_choices.dart';
import 'character_class.dart';
import 'character_resource.dart';
import 'character_sheet.dart';
import 'combat_summary.dart';
import 'dnd5e_character_json.dart';
import 'sheet_enums.dart';
import 'sheet_stats.dart';
import 'spell_preparation.dart';

const _defaultBase = <String, int>{
  'str': 10,
  'dex': 10,
  'con': 10,
  'int': 10,
  'wis': 10,
  'cha': 10,
};

enum MissingContent {
  classOrSubclass,
  race,
  spells,
  background,
  content;

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    classOrSubclass => l.characterModelsMissingClass,
    race => l.characterModelsMissingRace,
    spells => l.characterModelsMissingSpells,
    background => l.characterModelsMissingBackground,
    content => l.characterModelsMissingContent,
  };
}

class Dnd5eCharacter {
  const Dnd5eCharacter({
    this.raceIndex,
    this.raceName,
    this.subraceIndex,
    this.subraceName,
    this.backgroundIndex,
    this.backgroundName,
    this.alignment,
    this.applyRacialBonuses = true,
    this.hpMode = HpMode.fixed,
    this.baseAbilities = _defaultBase,
    this.hitPointsCurrent = 0,
    this.temporaryHitPoints = 0,
    this.deathSaveSuccesses = 0,
    this.deathSaveFailures = 0,
    this.isDead = false,
    this.exhaustionLevel = 0,
    this.conditions = const [],
    this.concentratingOnSpellIndex,
    this.inspiration = false,
    this.inspirationPoints = 0,
    required this.inspirationMax,
    this.hitDiceUsed = const {},
    this.classes = const [],
    this.proficiencies = const [],
    this.spells = const [],
    this.overrides = const [],
    this.resources = const [],
    this.spellSlots = const [],
    this.combat = const CombatSummary(),
    this.sheet = const CharacterSheet(),
    this.pendingLevelUpTo,
    this.spellPreparationPending = false,
    this.spellPreparationReason,
    this.invalidChoices = const [],
    this.restRollsPending = false,
    this.choices = const [],
    this.feats = const [],
    this.features = const [],
    this.optionCosts = const [],
    this.companion,
    this.companions = const [],
    this.companionFeature,
    this.companionPending = false,
    this.itemEnhancements = const [],
    this.itemEnhancementFeature,
    this.grafts = const [],
    this.entities = const [],
    this.entityGrants = const [],
    this.occupancy,
    this.raceCatalogMissing = false,
    this.backgroundCatalogMissing = false,
    this.catalogMissing = false,
    this.heightInches,
    this.weightPounds,
  });
  factory Dnd5eCharacter.fromJson(Map<String, dynamic> json) => dnd5eCharacterFromJson(json);
  static final _cache = Expando<Dnd5eCharacter>('dnd5e');
  static Dnd5eCharacter fromDetail(CharacterDetail detail) =>
      _cache[detail] ??= Dnd5eCharacter.fromJson(detail.raw);
  final String? raceIndex;
  final String? raceName;
  final String? subraceIndex;
  final String? subraceName;
  final String? backgroundIndex;
  final String? backgroundName;
  final String? alignment;
  final bool applyRacialBonuses;
  final HpMode hpMode;
  final Map<String, int> baseAbilities;
  final int hitPointsCurrent;
  final int temporaryHitPoints;
  final int deathSaveSuccesses;
  final int deathSaveFailures;
  final bool isDead;
  final int exhaustionLevel;
  final List<CharacterCondition> conditions;
  final String? concentratingOnSpellIndex;
  final bool inspiration;
  final int inspirationPoints;
  final int inspirationMax;
  final Map<String, int> hitDiceUsed;
  final List<CharacterClass> classes;
  final List<CharacterProficiency> proficiencies;
  final List<CharacterSpell> spells;
  final List<CharacterOverride> overrides;
  final List<CharacterResource> resources;
  final List<SpellSlot> spellSlots;
  final CombatSummary combat;
  final CharacterSheet sheet;
  final int? pendingLevelUpTo;
  final bool spellPreparationPending;
  final SpellPreparationReason? spellPreparationReason;
  final List<InvalidChoice> invalidChoices;
  final bool restRollsPending;
  final List<CharacterChoice> choices;
  final List<CharacterFeat> feats;
  final List<CharacterFeature> features;
  final List<CharacterOptionCost> optionCosts;
  final CharacterCompanion? companion;
  final List<CharacterCompanion> companions;
  final CompanionFeature? companionFeature;
  final bool companionPending;
  final List<CharacterItemEnhancement> itemEnhancements;
  final ItemEnhancementFeature? itemEnhancementFeature;
  final List<CharacterGraft> grafts;
  final List<CharacterEntity> entities;
  final List<EntityGrant> entityGrants;
  final EntityOccupancy? occupancy;
  final bool raceCatalogMissing;
  final bool backgroundCatalogMissing;
  final bool catalogMissing;
  final int? heightInches;
  final int? weightPounds;
  CharacterOptionCost? optionCost(String index) {
    for (final cost in optionCosts) {
      if (cost.index == index) return cost;
    }
    return null;
  }

  List<MissingContent> get missingContent {
    final missing = [
      if (classes.any((c) => c.catalogMissing)) MissingContent.classOrSubclass,
      if (raceCatalogMissing) MissingContent.race,
      if (spells.any((s) => s.catalogMissing)) MissingContent.spells,
      if (backgroundCatalogMissing) MissingContent.background,
    ];
    return missing.isEmpty && catalogMissing ? const [MissingContent.content] : missing;
  }

  int get totalLevel => classes.fold<int>(0, (sum, c) => sum + c.level);
  CharacterOverride? overrideOf(String field) {
    for (final o in overrides) {
      if (o.field == field) return o;
    }
    return null;
  }
}
