import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../i18n/glossary.dart';
import 'json_readers.dart';

class Condition {
  const Condition({
    required this.index,
    required this.name,
    this.description = const [],
    this.source,
    this.language,
    this.original,
    this.provenance,
  });

  factory Condition.fromJson(Map<String, dynamic> json) => Condition(
    provenance: CatalogProvenance.fromJson(json['provenance']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    description: jsonStrList(json['description']),
    source: jsonStrOrNull(json['source']),
  );

  final String index;
  final String name;

  final String? language;
  final ContentOriginal? original;

  String get displayName => elementTerm(
    GlossaryGroup.conditions,
    name,
    index: index,
    contentLanguage: language,
    original: original,
    capitalize: true,
  );

  String get originalName => original?.name ?? name;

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
    this.language,
    this.original,
  });

  factory RuleSummary.fromJson(Map<String, dynamic> json) => RuleSummary(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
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
  final String? language;
  final ContentOriginal? original;

  String get originalTitle => original?.text('title') ?? title;
}

class Rule extends RuleSummary {
  const Rule({
    required super.index,
    required super.title,
    super.category,
    super.tags,
    super.source,
    super.language,
    super.original,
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
      language: summary.language,
      original: summary.original,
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
    this.language,
    this.original,
  });

  factory ReferenceEntry.fromJson(Map<String, dynamic> json) => ReferenceEntry(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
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
  final String? language;
  final ContentOriginal? original;
}

class Skill {
  const Skill({
    required this.index,
    required this.name,
    this.ability,
    this.description = const [],
    this.language,
    this.original,
  });

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    ability: jsonStrOrNull(json['abilityIndex']),
    description: jsonStrList(json['description']),
  );

  final String index;
  final String name;
  final String? ability;
  final List<String> description;
  final String? language;
  final ContentOriginal? original;
}
