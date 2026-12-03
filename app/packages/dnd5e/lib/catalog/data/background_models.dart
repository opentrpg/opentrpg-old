import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'json_readers.dart';
import 'race_detail.dart';
import 'starting_equipment_models.dart';

class Background {
  const Background({
    required this.index,
    required this.name,
    this.featureName,
    this.featureDescription = const [],
    this.skillProficiencies = const [],
    this.startingEquipmentText,
    this.startingEquipment,
    this.source,
    this.choices = const OriginChoiceSpec(),
    this.personality,
    this.optionalTables = const [],
    this.toolProficiencies = const [],
    this.provenance,
  });

  factory Background.fromJson(Map<String, dynamic> json) => Background(
    provenance: CatalogProvenance.fromJson(json['provenance']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    featureName: jsonStrOrNull(json['featureName']),
    featureDescription: jsonStrList(json['featureDescription']),
    skillProficiencies: jsonNameList(json['skillProficiencies']),
    startingEquipmentText: jsonStrOrNull(json['startingEquipmentText']),
    startingEquipment: jsonMap(json['startingEquipment']).let(StartingEquipment.fromJson),
    source: jsonStrOrNull(json['source']),
    choices: OriginChoiceSpec.fromJson(json['choices']),
    personality: jsonMap(json['personality']).let(BackgroundPersonality.fromJson),
    optionalTables: jsonObjects(json['optionalTables'], BackgroundTable.fromJson),
    toolProficiencies: jsonStrList(json['toolProficiencies']),
  );

  final String index;
  final String name;

  final List<String> toolProficiencies;

  final String? source;

  final OriginChoiceSpec choices;

  final BackgroundPersonality? personality;

  final List<BackgroundTable> optionalTables;
  final String? featureName;
  final List<String> featureDescription;
  final List<String> skillProficiencies;
  final String? startingEquipmentText;
  final StartingEquipment? startingEquipment;

  final CatalogProvenance? provenance;
}

class BackgroundIdeal {
  const BackgroundIdeal({required this.text, this.alignment});

  factory BackgroundIdeal.fromJson(Map<String, dynamic> json) =>
      BackgroundIdeal(text: jsonStr(json['text']), alignment: jsonStrOrNull(json['alignment']));

  final String text;

  final String? alignment;
}

class BackgroundPersonality {
  const BackgroundPersonality({
    this.traits = const [],
    this.ideals = const [],
    this.bonds = const [],
    this.flaws = const [],
  });

  factory BackgroundPersonality.fromJson(Map<String, dynamic> json) => BackgroundPersonality(
    traits: jsonStrList(json['traits']),
    ideals: jsonObjects(json['ideals'], BackgroundIdeal.fromJson),
    bonds: jsonStrList(json['bonds']),
    flaws: jsonStrList(json['flaws']),
  );

  final List<String> traits;
  final List<BackgroundIdeal> ideals;
  final List<String> bonds;
  final List<String> flaws;
}

class BackgroundTable {
  const BackgroundTable({required this.key, required this.name, this.entries = const []});

  factory BackgroundTable.fromJson(Map<String, dynamic> json) => BackgroundTable(
    key: jsonStr(json['key']),
    name: jsonStr(json['name'], jsonStr(json['key'])),
    entries: jsonStrList(json['entries']),
  );

  final String key;
  final String name;
  final List<String> entries;
}
