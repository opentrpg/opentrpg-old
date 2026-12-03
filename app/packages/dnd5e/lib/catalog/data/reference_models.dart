import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import '../../i18n/glossary.dart';
import 'json_readers.dart';

class Condition {
  const Condition({
    required this.index,
    required this.name,
    this.description = const [],
    this.source,
    this.localizedName,
    this.provenance,
  });

  factory Condition.fromJson(Map<String, dynamic> json) => Condition(
    provenance: CatalogProvenance.fromJson(json['provenance']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    localizedName: localizedNameOf(json),
    description: jsonStrList(json['description']),
    source: jsonStrOrNull(json['source']),
  );

  final String index;
  final String name;

  final String? localizedName;

  String get displayName => localizedTerm(
    GlossaryGroup.conditions,
    name,
    index: index,
    localized: localizedName,
    capitalize: true,
  );

  final List<String> description;

  final String? source;

  final CatalogProvenance? provenance;
}

class RuleSummary {
  const RuleSummary({
    required this.index,
    required this.title,
    this.category = '',
    this.tags = const [],
    this.source,
  });

  factory RuleSummary.fromJson(Map<String, dynamic> json) => RuleSummary(
    index: jsonStr(json['index']),
    title: jsonStr(json['title'], jsonStr(json['index'])),
    category: jsonStr(json['category']),
    tags: jsonStrList(json['tags']),
    source: jsonStrOrNull(json['source']),
  );

  final String index;
  final String title;

  final String category;
  final List<String> tags;
  final String? source;
}

class Rule extends RuleSummary {
  const Rule({
    required super.index,
    required super.title,
    super.category,
    super.tags,
    super.source,
    this.body = const [],
    this.provenance,
  });

  factory Rule.fromJson(Map<String, dynamic> json) {
    final summary = RuleSummary.fromJson(json);
    return Rule(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      title: summary.title,
      category: summary.category,
      tags: summary.tags,
      source: summary.source,
      body: jsonStrList(json['body']),
    );
  }

  final List<String> body;

  final CatalogProvenance? provenance;
}

abstract final class ReferenceKinds {
  static const languages = 'languages';
  static const weaponProperties = 'weaponProperties';
  static const equipmentCategories = 'equipmentCategories';
  static const damageTypes = 'damageTypes';
  static const magicSchools = 'magicSchools';
  static const tools = 'tools';
  static const spellTags = 'spellTags';
}

class ReferenceEntry {
  const ReferenceEntry({
    required this.kind,
    required this.index,
    required this.name,
    this.description = const [],
    this.source,
  });

  factory ReferenceEntry.fromJson(Map<String, dynamic> json) => ReferenceEntry(
    kind: jsonStr(json['kind']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    description: jsonStrList(json['description']),
    source: jsonStrOrNull(json['source']),
  );

  final String kind;
  final String index;
  final String name;
  final List<String> description;
  final String? source;
}

class Skill {
  const Skill({required this.index, required this.name, this.ability, this.description = const []});

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    ability: jsonStrOrNull(jsonName(json['abilityIndex'] ?? json['ability'])),
    description: jsonStrList(json['description']),
  );

  final String index;
  final String name;
  final String? ability;
  final List<String> description;
}
