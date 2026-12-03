import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../i18n/glossary.dart';
import 'json_readers.dart';
import 'race_detail.dart';
import 'starting_equipment_models.dart';

class Background {
  const Background({
    required this.index,
    required this.name,
    this.featureName,
    this.featureDescription = const [],
    this.startingEquipmentText,
    this.startingEquipment,
    this.source,
    this.choices = const OriginChoiceSpec(),
    this.personality,
    this.optionalTables = const [],
    this.provenance,
    this.language,
    this.original,
  });

  factory Background.fromJson(Map<String, dynamic> json) => Background(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    provenance: CatalogProvenance.fromJson(json['provenance']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    featureName: jsonStrOrNull(json['featureName']),
    featureDescription: jsonStrList(json['featureDescription']),
    startingEquipmentText: jsonStrOrNull(json['startingEquipmentText']),
    startingEquipment: jsonMap(json['startingEquipment']).let(StartingEquipment.fromJson),
    source: jsonStrOrNull(json['source']),
    choices: OriginChoiceSpec.fromJson(json['choices']),
    personality: jsonMap(json['personality']).let(BackgroundPersonality.fromJson),
    optionalTables: jsonObjects(json['optionalTables'], BackgroundTable.fromJson),
  );

  final String index;
  final String name;

  final String? source;

  final OriginChoiceSpec choices;

  final BackgroundPersonality? personality;

  final List<BackgroundTable> optionalTables;
  final String? featureName;
  final List<String> featureDescription;
  final String? startingEquipmentText;
  final StartingEquipment? startingEquipment;

  final CatalogProvenance? provenance;

  final String? language;
  final ContentOriginal? original;

  String get originalName => original?.name ?? name;

  String get displayName => elementTerm(
    GlossaryGroup.backgrounds,
    name,
    index: index,
    contentLanguage: language,
    original: original,
    capitalize: true,
  );
}

class BackgroundTableEntry {
  const BackgroundTableEntry({required this.text, this.tags = const {}});

  factory BackgroundTableEntry.fromJson(Map<String, dynamic> json) => BackgroundTableEntry(
    text: jsonStr(json['text']),
    tags: {
      for (final e in (jsonMap(json['tags']) ?? const <String, dynamic>{}).entries)
        e.key: jsonStr(e.value),
    },
  );

  static const alignmentTag = 'alignment';

  final String text;

  final Map<String, String> tags;
}

List<BackgroundTableEntry> _entries(Object? value) =>
    jsonObjects(value, BackgroundTableEntry.fromJson);

class BackgroundPersonality {
  const BackgroundPersonality({
    this.traits = const [],
    this.ideals = const [],
    this.bonds = const [],
    this.flaws = const [],
  });

  factory BackgroundPersonality.fromJson(Map<String, dynamic> json) => BackgroundPersonality(
    traits: _entries(json['traits']),
    ideals: _entries(json['ideals']),
    bonds: _entries(json['bonds']),
    flaws: _entries(json['flaws']),
  );

  final List<BackgroundTableEntry> traits;
  final List<BackgroundTableEntry> ideals;
  final List<BackgroundTableEntry> bonds;
  final List<BackgroundTableEntry> flaws;
}

class BackgroundTable {
  const BackgroundTable({
    required this.key,
    required this.name,
    this.entries = const [],
    this.originalName,
  });

  factory BackgroundTable.fromJson(Map<String, dynamic> json) => BackgroundTable(
    key: jsonStr(json['key']),
    name: jsonStr(json['name'], jsonStr(json['key'])),
    entries: _entries(json['entries']),
    originalName: jsonStrOrNull(json['originalName']),
  );

  final String key;
  final String name;
  final List<BackgroundTableEntry> entries;
  final String? originalName;
}
