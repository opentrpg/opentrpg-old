import 'package:opentrpg_core/core/requirements/requirement.dart';

import '../../i18n/glossary.dart';
import 'json_support.dart';

class ChoiceItem {
  const ChoiceItem({required this.index, required this.name});
  factory ChoiceItem.fromJson(Map<String, dynamic> json) {
    final index = jsonStr(json['index']);
    return ChoiceItem(index: index, name: jsonStr(json['name'], index));
  }
  final String index;
  final String name;
}

class CharacterChoice {
  const CharacterChoice({
    this.id = '',
    required this.level,
    required this.classIndex,
    required this.key,
    required this.name,
    this.kind = '',
    this.selected = const [],
    this.replaced = const [],
    this.asi = const {},
    this.feat,
    this.ability,
  });
  factory CharacterChoice.fromJson(Map<String, dynamic> json) {
    final feat = jsonMap(json['feat']);
    return CharacterChoice(
      id: jsonStr(json['id']),
      level: jsonInt(json['level']) ?? 1,
      classIndex: jsonStr(json['classIndex']),
      key: jsonStr(json['key']),
      name: jsonStr(json['name'], jsonStr(json['key'])),
      kind: jsonStr(json['kind']),
      selected: jsonObjects(json['selected'], ChoiceItem.fromJson),
      replaced: jsonObjects(json['replaced'], ChoiceItem.fromJson),
      asi: jsonIntMap(json['asi']),
      feat: feat == null ? null : ChoiceItem.fromJson(feat),
      ability: jsonStrOrNull(json['ability']),
    );
  }
  final String id;
  final int level;
  final String classIndex;
  final String key;
  final String name;
  String get displayName => featureName(name);
  final String kind;
  final List<ChoiceItem> selected;
  final List<ChoiceItem> replaced;
  final Map<String, int> asi;
  final ChoiceItem? feat;
  final String? ability;
}

class CharacterFeat {
  const CharacterFeat({
    required this.index,
    required this.name,
    this.description = const [],
    this.prerequisitesText,
    this.ability,
    this.level = 0,
    this.classIndex,
    this.trigger,
    this.requirements = const [],
    this.uses,
    this.language,
  });
  factory CharacterFeat.fromJson(Map<String, dynamic> json) {
    final index = jsonStr(json['index']);
    return CharacterFeat(
      trigger: triggerFromJson(json['trigger']),
      requirements: requirementsFromJson(json['requirements']),
      uses: ElementUses.maybeFromJson(json['uses']),
      index: index,
      name: jsonStr(json['name'], index),
      description: jsonStrings(json['description']),
      prerequisitesText: jsonStrOrNull(json['prerequisitesText']),
      ability: jsonStrOrNull(json['ability']),
      level: jsonInt(json['level']) ?? 0,
      classIndex: jsonStrOrNull(json['classIndex']),
      language: jsonStrOrNull(json['language']),
    );
  }
  final String index;
  final String name;
  final List<String> description;
  final String? prerequisitesText;
  final String? ability;
  final int level;
  final String? classIndex;
  final String? trigger;
  final List<Requirement> requirements;
  final ElementUses? uses;
  final String? language;
}

class CharacterFeature {
  const CharacterFeature({
    required this.index,
    required this.name,
    required this.classIndex,
    required this.className,
    this.subclassIndex,
    this.subclassName,
    this.level = 0,
    this.description = const [],
    this.trigger,
    this.requirements = const [],
    this.uses,
    this.language,
  });
  factory CharacterFeature.fromJson(Map<String, dynamic> json) {
    final index = jsonStr(json['index']);
    final classIndex = jsonStr(json['classIndex']);
    return CharacterFeature(
      index: index,
      name: jsonStr(json['name'], index),
      classIndex: classIndex,
      className: jsonStr(json['className'], classIndex),
      subclassIndex: jsonStrOrNull(json['subclassIndex']),
      subclassName: jsonStrOrNull(json['subclassName']),
      level: jsonInt(json['level']) ?? 0,
      description: jsonStrings(json['description']),
      trigger: triggerFromJson(json['trigger']),
      requirements: requirementsFromJson(json['requirements']),
      uses: ElementUses.maybeFromJson(json['uses']),
      language: jsonStrOrNull(json['language']),
    );
  }
  final String index;
  final String name;
  final String classIndex;
  final String className;
  final String? subclassIndex;
  final String? subclassName;
  final int level;
  final List<String> description;
  final String? trigger;
  final List<Requirement> requirements;
  final ElementUses? uses;
  final String? language;
}
