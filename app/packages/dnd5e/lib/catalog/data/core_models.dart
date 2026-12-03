import 'json_readers.dart';

class Attribution {
  const Attribution({required this.ruleset, required this.license, required this.text});

  factory Attribution.fromJson(Map<String, dynamic> json) => Attribution(
    ruleset: jsonStr(json['ruleset']),
    license: jsonStr(json['license']),
    text: jsonStr(json['text']),
  );

  final String ruleset;
  final String license;
  final String text;
}

class AbilityBonus {
  const AbilityBonus({required this.ability, required this.bonus});

  factory AbilityBonus.fromJson(Map<String, dynamic> json) =>
      AbilityBonus(ability: jsonName(json['ability']), bonus: jsonInt(json['bonus']) ?? 0);

  final String ability;
  final int bonus;
}

class Feature {
  const Feature({
    required this.index,
    required this.name,
    this.classIndex,
    this.subclassIndex,
    this.level = 0,
    this.description = const [],
    this.trigger,
  });

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
    trigger: jsonStrOrNull(json['trigger']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    classIndex: jsonStrOrNull(json['classIndex']),
    subclassIndex: jsonStrOrNull(json['subclassIndex']),
    level: jsonInt(json['level']) ?? 0,
    description: jsonStrList(json['description']),
  );

  final String index;
  final String name;
  final String? classIndex;
  final String? subclassIndex;
  final int level;
  final List<String> description;

  final String? trigger;

  Feature withLevel(int level) => Feature(
    trigger: trigger,
    index: index,
    name: name,
    classIndex: classIndex,
    subclassIndex: subclassIndex,
    level: level,
    description: description,
  );
}
