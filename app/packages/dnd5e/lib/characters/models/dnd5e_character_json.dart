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

Dnd5eCharacter dnd5eCharacterFromJson(Map<String, dynamic> json) {
  final nested = jsonMap(json['baseAbilities']) ?? const {};
  int base(String key) =>
      jsonInt(json['base${capitalizedIndex(key)}']) ?? jsonInt(nested[key]) ?? 10;
  final used = jsonMap(json['hitDiceUsed']) ?? const {};
  return Dnd5eCharacter(
    raceIndex: jsonStrOrNull(json['raceIndex']),
    raceName: jsonStrOrNull(json['raceName']),
    subraceIndex: jsonStrOrNull(json['subraceIndex']),
    subraceName: jsonStrOrNull(json['subraceName']),
    backgroundIndex: jsonStrOrNull(json['backgroundIndex']),
    backgroundName: jsonStrOrNull(json['backgroundName']),
    alignment: jsonStrOrNull(json['alignment']),
    applyRacialBonuses: jsonBool(json['applyRacialBonuses'], true),
    hpMode: HpMode.fromApi(json['hpMode']),
    baseAbilities: {for (final k in abilityKeys) k: base(k)},
    hitPointsCurrent: jsonInt(json['hitPointsCurrent']) ?? 0,
    temporaryHitPoints: jsonInt(json['temporaryHitPoints']) ?? 0,
    deathSaveSuccesses: jsonInt(json['deathSaveSuccesses']) ?? 0,
    deathSaveFailures: jsonInt(json['deathSaveFailures']) ?? 0,
    isDead: jsonBool(json['isDead']),
    exhaustionLevel: jsonInt(json['exhaustionLevel']) ?? 0,
    conditions: jsonObjects(json['conditions'], CharacterCondition.fromJson),
    concentratingOnSpellIndex: jsonStrOrNull(json['concentratingOnSpellIndex']),
    inspiration: jsonBool(json['inspiration']),
    inspirationPoints:
        jsonInt(json['inspirationPoints']) ?? (jsonBool(json['inspiration']) ? 1 : 0),
    inspirationMax:
        jsonInt(json['inspirationMax']) ?? (throw const FormatException('inspirationMax')),
    hitDiceUsed: {for (final e in used.entries) e.key: jsonInt(e.value) ?? 0},
    classes: jsonObjects(json['classes'], CharacterClass.fromJson),
    proficiencies: jsonObjects(json['proficiencies'], CharacterProficiency.fromJson),
    spells: jsonObjects(json['spells'], CharacterSpell.fromJson),
    overrides: jsonObjects(json['overrides'], CharacterOverride.fromJson),
    resources: jsonObjects(json['resources'], CharacterResource.fromJson),
    spellSlots: jsonObjects(json['spellSlots'], SpellSlot.fromJson),
    combat: CombatSummary.fromJson(json['combat']),
    sheet: CharacterSheet.fromJson(jsonMap(json['sheet']) ?? const {}),
    pendingLevelUpTo: jsonInt(json['pendingLevelUpTo']),
    spellPreparationPending: jsonBool(json['spellPreparationPending']),
    spellPreparationReason: SpellPreparationReason.fromApi(json['spellPreparationReason']),
    invalidChoices: jsonObjects(json['invalidChoices'], InvalidChoice.fromJson),
    restRollsPending: jsonBool(json['restRollsPending']),
    choices: jsonObjects(json['choices'], CharacterChoice.fromJson),
    feats: jsonObjects(json['feats'], CharacterFeat.fromJson),
    features: jsonObjects(json['features'], CharacterFeature.fromJson),
    optionCosts: jsonObjects(json['optionCosts'], CharacterOptionCost.fromJson),
    companion: jsonMap(json['companion']) == null
        ? null
        : CharacterCompanion.fromJson(jsonMap(json['companion'])!),
    companions: json['companions'] is List
        ? jsonObjects(json['companions'], CharacterCompanion.fromJson)
        : [
            if (jsonMap(json['companion']) case final Map<String, dynamic> one)
              CharacterCompanion.fromJson(one),
          ],
    companionFeature: jsonMap(json['companionFeature']) == null
        ? null
        : CompanionFeature.fromJson(jsonMap(json['companionFeature'])!),
    companionPending: jsonBool(json['companionPending']),
    itemEnhancements: jsonObjects(json['itemEnhancements'], CharacterItemEnhancement.fromJson),
    itemEnhancementFeature: jsonMap(json['itemEnhancementFeature']) == null
        ? null
        : ItemEnhancementFeature.fromJson(jsonMap(json['itemEnhancementFeature'])!),
    grafts: jsonObjects(json['grafts'], CharacterGraft.fromJson),
    entities: jsonObjects(json['entities'], CharacterEntity.fromJson),
    entityGrants: jsonObjects(json['entityGrants'], EntityGrant.fromJson),
    occupancy: EntityOccupancy.maybeFromJson(json['occupancy']),
    raceCatalogMissing: jsonBool(json['raceCatalogMissing']),
    backgroundCatalogMissing: jsonBool(json['backgroundCatalogMissing']),
    catalogMissing: jsonBool(json['catalogMissing']),
    heightInches: jsonInt(json['heightInches']),
    weightPounds: jsonInt(json['weightPounds']),
  );
}
