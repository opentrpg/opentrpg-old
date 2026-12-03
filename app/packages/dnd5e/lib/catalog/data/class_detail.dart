import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'class_models.dart';
import 'class_subclass_models.dart';
import 'core_models.dart';
import 'json_readers.dart';
import 'starting_equipment_models.dart';

class ClassResource {
  const ClassResource({
    required this.key,
    required this.name,
    this.max = '',
    this.maxByLevel,
    this.recharge = '',
    this.rechargeText,
    this.timing = 'Any',
    this.allows = const [],
    this.originalName,
  });

  factory ClassResource.fromJson(Map<String, dynamic> json) {
    final byLevel = jsonMap(json['maxByLevel']);
    return ClassResource(
      key: jsonStr(json['key']),
      name: jsonStr(json['name'], jsonStr(json['key'])),
      max: jsonStr(json['max']),
      maxByLevel: byLevel == null
          ? null
          : {
              for (final e in byLevel.entries)
                if ((int.tryParse(e.key), jsonInt(e.value)) case (final int level, final int v))
                  level: v,
            },
      recharge: jsonStr(json['recharge']),
      rechargeText: jsonStrOrNull(json['rechargeText']),
      timing: jsonStr(json['timing'], 'Any'),
      allows: jsonStrList(json['allows']),
      originalName: jsonStrOrNull(json['originalName']),
    );
  }

  final String? originalName;
  final String key;
  final String name;

  final String max;

  final Map<int, int>? maxByLevel;

  final String recharge;

  final String? rechargeText;

  final String timing;

  final List<String> allows;
}

class ClassDetail extends ClassSummary {
  const ClassDetail({
    required super.index,
    required super.name,
    super.hitDie,
    super.isSpellcaster,
    super.spellcastingAbility,
    super.source,
    super.language,
    super.original,
    this.description = const [],
    this.subclassLevel = 0,
    this.spellcasting,
    this.multiclassing,
    this.resources = const [],
    this.spellcastingLevel = 0,
    this.savingThrows = const [],
    this.proficiencies = const [],
    this.subclassFlavor,
    this.startingEquipmentText,
    this.startingEquipment,
    this.skillChoices = const SkillChoices(),
    this.levels = const [],
    this.subclasses = const [],
    this.features = const [],
    super.auxiliary,
    this.prerequisitesText,
    this.countsAsCasterLevel = false,
    this.hasLevelOneChoices = false,
    this.toolProficiencies = const [],
    this.provenance,
    this.preparedAtLevelOne,
    this.spellbookStartingSpells,
  });

  factory ClassDetail.fromJson(Map<String, dynamic> json) {
    final summary = ClassSummary.fromJson(json);
    final features = jsonObjects(json['features'], Feature.fromJson);
    final byIndex = {for (final f in features) f.index: f};
    var levels = jsonObjects(json['levels'], (e) => ClassLevel.fromJson(e, resolve: byIndex));
    levels.sort((a, b) => a.level.compareTo(b.level));
    if (levels.every((l) => l.features.isEmpty) && features.isNotEmpty) {
      levels = [
        for (final l in levels)
          l.withFeatures([
            for (final f in features)
              if (f.level == l.level) f,
          ]),
      ];
    }
    return ClassDetail(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      name: summary.name,
      language: summary.language,
      original: summary.original,
      hitDie: summary.hitDie,
      isSpellcaster: summary.isSpellcaster,
      spellcastingAbility: summary.spellcastingAbility,
      source: summary.source,
      description: jsonStrList(json['description']),
      subclassLevel: jsonInt(json['subclassLevel']) ?? 0,
      spellcasting: jsonMap(json['spellcasting']).let(ClassSpellcasting.fromJson),
      multiclassing: jsonMap(json['multiclassing']).let(ClassMulticlassing.fromJson),
      resources: jsonObjects(json['resources'], ClassResource.fromJson),
      spellcastingLevel: jsonInt(json['spellcastingLevel']) ?? 0,
      savingThrows: jsonStrList(json['savingThrows']),
      proficiencies: jsonStrList(json['proficiencyNames']),
      subclassFlavor: jsonStrOrNull(json['subclassFlavor']),
      startingEquipmentText: jsonStrOrNull(json['startingEquipmentText']),
      startingEquipment: jsonMap(json['startingEquipment']).let(StartingEquipment.fromJson),
      skillChoices:
          jsonMap(json['skillChoices']).let(SkillChoices.fromJson) ?? const SkillChoices(),
      levels: levels,
      subclasses: jsonObjects(json['subclasses'], Subclass.fromJson),
      features: features,
      auxiliary: summary.auxiliary,
      prerequisitesText: jsonStrOrNull(json['prerequisitesText']),
      countsAsCasterLevel: jsonBool(json['countsAsCasterLevel']),
      hasLevelOneChoices: jsonBool(json['hasLevelOneChoices']),
      toolProficiencies: jsonStrList(json['toolProficiencies']),
      preparedAtLevelOne: jsonMap(json['preparedAtLevelOne']).let(
        (p) => (base: jsonInt(p['base']) ?? 0, abilities: jsonStrList(p['abilities'])),
      ),
      spellbookStartingSpells: jsonInt(json['spellbookStartingSpells']),
    );
  }

  final ({int base, List<String> abilities})? preparedAtLevelOne;

  final int? spellbookStartingSpells;

  final List<String> toolProficiencies;

  final bool hasLevelOneChoices;

  final String? prerequisitesText;

  final bool countsAsCasterLevel;

  final int spellcastingLevel;

  final List<String> description;

  final int subclassLevel;

  final ClassSpellcasting? spellcasting;

  final ClassMulticlassing? multiclassing;

  final List<ClassResource> resources;

  final List<String> savingThrows;
  final List<String> proficiencies;
  final String? subclassFlavor;
  final String? startingEquipmentText;

  final StartingEquipment? startingEquipment;
  final SkillChoices skillChoices;
  final List<ClassLevel> levels;
  final List<Subclass> subclasses;
  final List<Feature> features;

  bool get hasSpellSlots => isSpellcaster || levels.any((l) => l.spellSlots.any((s) => s > 0));

  final CatalogProvenance? provenance;
}
