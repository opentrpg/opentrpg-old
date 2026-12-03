import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'json_readers.dart';

class SpellSummary {
  const SpellSummary({
    required this.index,
    required this.name,
    required this.level,
    this.school,
    this.castingTime,
    this.concentration = false,
    this.ritual = false,
    this.classes = const [],
    this.source,
    this.category,
    this.expandedBy = const [],
    this.tags = const [],
    this.trigger,
    this.language,
    this.original,
  });

  factory SpellSummary.fromJson(Map<String, dynamic> json) => SpellSummary(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    trigger: jsonStrOrNull(json['trigger']),
    tags: jsonStrList(json['tags']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    level: jsonInt(json['level']) ?? 0,
    school: jsonStrOrNull(json['school']),
    castingTime: jsonStrOrNull(json['castingTime']),
    concentration: jsonBool(json['concentration']),
    ritual: jsonBool(json['ritual']),
    classes: spellClassNames(json),
    source: jsonStrOrNull(json['source']),
    category: jsonStrOrNull(json['category']),
    expandedBy: [
      for (final e in json['expandedBy'] is List ? json['expandedBy'] as List : const [])
        if (e is Map<String, dynamic>) SpellExpansion.fromJson(e),
    ],
  );

  final String index;
  final String name;

  final String? category;

  final String? source;

  final int level;
  final String? school;
  final String? castingTime;
  final bool concentration;
  final bool ritual;

  final List<String> classes;

  final List<SpellExpansion> expandedBy;

  final List<String> tags;

  final String? trigger;

  final String? language;
  final ContentOriginal? original;

  String get originalName => original?.name ?? name;
}

class SpellExpansion {
  const SpellExpansion({
    required this.subclassIndex,
    required this.subclassName,
    required this.classIndex,
  });

  factory SpellExpansion.fromJson(Map<String, dynamic> json) => SpellExpansion(
    subclassIndex: jsonStr(json['subclassIndex']),
    subclassName: jsonStr(json['subclassName'], jsonStr(json['subclassIndex'])),
    classIndex: jsonStr(json['classIndex']),
  );

  final String subclassIndex;
  final String subclassName;
  final String classIndex;

  String label(Dnd5eLocalizations l) => l.catalogFormatExpandedList(subclassName);
}

List<String> spellClassNames(Map<String, dynamic> json) => [
  for (final index in jsonStrList(json['classIndexes'])) titleFromIndex(index),
];

String? damageText(Object? value) {
  if (value is Map) {
    final dice = jsonStr(value['dice']);
    final type = jsonStr(value['type']);
    final text = [dice, type].where((e) => e.isNotEmpty).join(' ');
    return text.isEmpty ? null : text;
  }
  return jsonStrOrNull(value);
}

Map<int, String> damageLevelMap(Object? value) {
  if (value is! Map) return const {};
  final map = <int, String>{};
  for (final e in value.entries) {
    final level = int.tryParse('${e.key}');
    final dice = '${e.value}'.trim();
    if (level != null && dice.isNotEmpty) map[level] = dice;
  }
  return map;
}
