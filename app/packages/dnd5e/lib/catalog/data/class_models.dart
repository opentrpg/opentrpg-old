import 'dart:convert';

import 'package:flutter/painting.dart' show Color;
import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../i18n/glossary.dart';

import 'core_models.dart';
import 'json_readers.dart';

int? parseHitDie(Object? value) {
  if (value is num) return value.toInt();
  final match = RegExp(r'\d+').firstMatch(jsonStr(value));
  return match == null ? null : int.parse(match.group(0)!);
}

Color? parseClassColor(Object? value) {
  final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(jsonStr(value));
  return match == null ? null : Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}

class ClassSummary {
  const ClassSummary({
    required this.index,
    required this.name,
    this.hitDie,
    this.isSpellcaster = false,
    this.spellcastingAbility,
    this.source,
    this.auxiliary = false,
    this.color,
    this.language,
    this.original,
  });

  factory ClassSummary.fromJson(Map<String, dynamic> json) => ClassSummary(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    hitDie: parseHitDie(json['hitDie']),
    isSpellcaster: jsonBool(json['isSpellcaster']) || json['spellcastingAbility'] != null,
    spellcastingAbility: jsonStrOrNull(json['spellcastingAbility']),
    source: jsonStrOrNull(json['source']),
    auxiliary: jsonBool(json['auxiliary']),
    color: parseClassColor(json['color']),
  );

  final String index;
  final String name;

  final String? language;
  final ContentOriginal? original;

  String get displayName => elementTerm(
    GlossaryGroup.classes,
    name,
    index: index,
    contentLanguage: language,
    original: original,
  );

  String get originalName => original?.name ?? name;

  final int? hitDie;
  final bool isSpellcaster;
  final String? spellcastingAbility;

  final bool auxiliary;

  final Color? color;

  final String? source;
}

class ClassLevel {
  const ClassLevel({
    required this.level,
    this.profBonus,
    this.abilityScoreBonuses = 0,
    this.features = const [],
    this.cantripsKnown,
    this.spellsKnown,
    this.spellSlots = const [0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.classSpecific = const {},
  });

  factory ClassLevel.fromJson(
    Map<String, dynamic> json, {
    Map<String, Feature> resolve = const {},
  }) {
    final features = <Feature>[];
    final inline = json['features'];
    if (inline is List) {
      for (final e in inline) {
        if (e is Map) {
          features.add(Feature.fromJson(Map<String, dynamic>.from(e)));
        } else if (e != null) {
          features.add(
            resolve[jsonStr(e)] ?? Feature(index: jsonStr(e), name: titleFromIndex(jsonStr(e))),
          );
        }
      }
    }
    if (features.isEmpty) {
      for (final index in jsonStrList(json['featureIndexes'])) {
        features.add(resolve[index] ?? Feature(index: index, name: titleFromIndex(index)));
      }
    }
    final slots = [for (final e in (json['spellSlots'] as List? ?? const [])) jsonInt(e) ?? 0];
    while (slots.length < 9) {
      slots.add(0);
    }
    var classSpecific = json['classSpecific'];
    if (classSpecific is String) {
      try {
        classSpecific = jsonDecode(classSpecific);
      } on FormatException {
        classSpecific = null;
      }
    }
    return ClassLevel(
      level: jsonInt(json['level']) ?? 0,
      profBonus: jsonInt(json['profBonus']),
      abilityScoreBonuses: jsonInt(json['abilityScoreBonuses']) ?? 0,
      features: features,
      cantripsKnown: jsonInt(json['cantripsKnown']),
      spellsKnown: jsonInt(json['spellsKnown']),
      spellSlots: slots.take(9).toList(),
      classSpecific: jsonMap(classSpecific) ?? const {},
    );
  }

  final int level;
  final int? profBonus;
  final int abilityScoreBonuses;
  final List<Feature> features;
  final int? cantripsKnown;
  final int? spellsKnown;

  final List<int> spellSlots;
  final Map<String, dynamic> classSpecific;

  ClassLevel withFeatures(List<Feature> features) => ClassLevel(
    level: level,
    profBonus: profBonus,
    abilityScoreBonuses: abilityScoreBonuses,
    features: features,
    cantripsKnown: cantripsKnown,
    spellsKnown: spellsKnown,
    spellSlots: spellSlots,
    classSpecific: classSpecific,
  );
}
