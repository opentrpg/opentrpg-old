import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'json_readers.dart';
import 'spell_models.dart';

class SpellDetail extends SpellSummary {
  const SpellDetail({
    required super.index,
    required super.name,
    required super.level,
    super.school,
    super.castingTime,
    super.concentration,
    super.ritual,
    super.classes,
    super.source,
    super.category,
    super.expandedBy,
    super.tags,
    super.trigger,
    super.language,
    super.original,
    this.range,
    this.components = const [],
    this.material,
    this.duration,
    this.description = const [],
    this.higherLevel = const [],
    this.attackType,
    this.damage,
    this.damageType,
    this.damageAtSlotLevel = const {},
    this.damageAtCharacterLevel = const {},
    this.healAtSlotLevel = const {},
    this.dcAbility,
    this.ritualForClasses = const [],
    this.provenance,
  });

  factory SpellDetail.fromJson(Map<String, dynamic> json) {
    final summary = SpellSummary.fromJson(json);
    return SpellDetail(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      name: summary.name,
      level: summary.level,
      school: summary.school,
      castingTime: summary.castingTime,
      concentration: summary.concentration,
      ritual: summary.ritual,
      classes: summary.classes,
      source: summary.source,
      category: summary.category,
      expandedBy: summary.expandedBy,
      tags: summary.tags,
      trigger: summary.trigger,
      language: summary.language,
      original: summary.original,
      range: jsonStrOrNull(json['range']),
      components: jsonStrList(json['components']),
      material: jsonStrOrNull(json['material']),
      duration: jsonStrOrNull(json['duration']),
      description: jsonStrList(json['description']),
      higherLevel: jsonStrList(json['higherLevel']),
      attackType: jsonStrOrNull(json['attackType']),
      damage: damageText(json['damage']),
      damageType: json['damage'] is Map ? jsonStrOrNull(json['damage']['type']) : null,
      damageAtSlotLevel: damageLevelMap(jsonMap(json['damage'])?['atSlotLevel']),
      damageAtCharacterLevel: damageLevelMap(jsonMap(json['damage'])?['atCharacterLevel']),
      healAtSlotLevel: damageLevelMap(json['healAtSlotLevel']),
      dcAbility: jsonStrOrNull(json['dcAbility']),
      ritualForClasses: jsonStrList(json['ritualForClasses']),
    );
  }

  final List<String> ritualForClasses;

  final String? range;

  final List<String> components;
  final String? material;
  final String? duration;
  final List<String> description;
  final List<String> higherLevel;
  final String? attackType;
  final String? damage;

  final String? damageType;

  final Map<int, String> damageAtSlotLevel;

  final Map<int, String> damageAtCharacterLevel;

  final Map<int, String> healAtSlotLevel;

  final String? dcAbility;

  final CatalogProvenance? provenance;
}
