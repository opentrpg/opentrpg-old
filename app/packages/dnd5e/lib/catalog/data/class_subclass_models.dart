import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../i18n/glossary.dart';

import 'core_models.dart';
import 'json_readers.dart';

List<Feature> subclassFeatures(Map<String, dynamic> json) {
  final features = <Feature>[];
  final levels = json['levels'];
  if (levels is List) {
    for (final entry in levels) {
      final level = jsonMap(entry);
      if (level == null) continue;
      final levelNumber = jsonInt(level['level']) ?? 0;
      for (final feature in jsonObjects(level['features'], Feature.fromJson)) {
        features.add(feature.level == 0 ? feature.withLevel(levelNumber) : feature);
      }
    }
  }
  if (features.isEmpty) features.addAll(jsonObjects(json['features'], Feature.fromJson));
  final order = {for (var i = 0; i < features.length; i++) features[i]: i};
  features.sort((a, b) {
    final byLevel = a.level.compareTo(b.level);
    return byLevel != 0 ? byLevel : order[a]!.compareTo(order[b]!);
  });
  return features;
}

Map<int, List<String>> subclassGrantedProficiencies(Map<String, dynamic> json) => {
  for (final level in jsonObjects(json['levels'], (m) => m))
    if (jsonGrantedProficiencies(level['grants']) case final granted when granted.isNotEmpty)
      jsonInt(level['level']) ?? 0: granted,
};

class Subclass {
  const Subclass({
    required this.index,
    required this.name,
    this.flavor,
    this.description = const [],
    this.features = const [],
    this.grantedProficiencies = const {},
    this.source,
    this.language,
    this.original,
  });

  factory Subclass.fromJson(Map<String, dynamic> json) => Subclass(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    flavor: jsonStrOrNull(json['flavor']),
    description: jsonStrList(json['description']),
    features: subclassFeatures(json),
    grantedProficiencies: subclassGrantedProficiencies(json),
    source: jsonStrOrNull(json['source']),
  );

  final String index;
  final String name;

  final String? language;
  final ContentOriginal? original;

  String get displayName => elementTerm(
    GlossaryGroup.subclasses,
    name,
    index: index,
    contentLanguage: language,
    original: original,
  );

  String get originalName => original?.name ?? name;

  final String? source;
  final String? flavor;
  final List<String> description;
  final List<Feature> features;
  final Map<int, List<String>> grantedProficiencies;
}

class SkillChoices {
  const SkillChoices({this.choose = 0, this.from = const []});

  factory SkillChoices.fromJson(Map<String, dynamic> json) =>
      SkillChoices(choose: jsonInt(json['choose']) ?? 0, from: jsonStrList(json['from']));

  final int choose;
  final List<String> from;
}

class ClassSpellcasting {
  const ClassSpellcasting({
    this.progression = '',
    this.preparation = '',
    this.ritual = false,
    this.focus,
    this.maxSpellLevel = const {},
    this.hitPointCost = const [],
    this.usesResource,
    this.treatAsRitual = const [],
  });

  factory ClassSpellcasting.fromJson(Map<String, dynamic> json) => ClassSpellcasting(
    progression: jsonStr(json['progression']),
    preparation: jsonStr(json['preparation']),
    ritual: jsonBool(json['ritual']),
    focus: jsonStrOrNull(json['focus']),
    maxSpellLevel: {
      for (final e in (jsonMap(json['maxSpellLevel']) ?? const <String, dynamic>{}).entries)
        if ((int.tryParse(e.key), jsonInt(e.value)) case (final int level, final int max))
          level: max,
    },
    hitPointCost: [
      for (final v in (json['hitPointCost'] as List?) ?? const [])
        if (jsonInt(v) case final int cost) cost,
    ],
    usesResource: jsonStrOrNull(json['usesResource']),
    treatAsRitual: jsonStrList(json['treatAsRitual']),
  );

  final String progression;

  final Map<int, int> maxSpellLevel;

  final List<int> hitPointCost;

  final String? usesResource;

  final List<String> treatAsRitual;

  final String preparation;
  final bool ritual;

  final String? focus;
}

class ClassMulticlassing {
  const ClassMulticlassing({
    this.prerequisites = const {},
    this.armor = const [],
    this.weapons = const [],
    this.tools = const [],
    this.skills = 0,
  });

  factory ClassMulticlassing.fromJson(Map<String, dynamic> json) => ClassMulticlassing(
    prerequisites: {
      for (final e in (jsonMap(json['prerequisites']) ?? const <String, dynamic>{}).entries)
        if (jsonInt(e.value) case final int v) e.key: v,
    },
    armor: jsonStrList(json['armor']),
    weapons: jsonStrList(json['weapons']),
    tools: jsonStrList(json['tools']),
    skills: jsonInt(json['skills']) ?? 0,
  );

  final Map<String, int> prerequisites;
  final List<String> armor;
  final List<String> weapons;
  final List<String> tools;

  final int skills;
}
