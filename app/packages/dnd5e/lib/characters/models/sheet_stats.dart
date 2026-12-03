import 'json_support.dart';

const abilityKeys = <String>['str', 'dex', 'con', 'int', 'wis', 'cha'];

class SpellSlot {
  const SpellSlot({required this.level, required this.max, required this.used});
  factory SpellSlot.fromJson(Map<String, dynamic> json) => SpellSlot(
    level: jsonInt(json['level']) ?? 0,
    max: jsonInt(json['max']) ?? 0,
    used: jsonInt(json['used']) ?? 0,
  );
  final int level;
  final int max;
  final int used;
}

const concentrationConditionIndex = 'concentration';
const ritualConditionPrefix = 'ritual-';

class CharacterCondition {
  const CharacterCondition({required this.index, this.note});
  factory CharacterCondition.fromJson(Map<String, dynamic> json) =>
      CharacterCondition(index: jsonStr(json['index']), note: jsonStrOrNull(json['note']));
  final String index;
  final String? note;
  Map<String, dynamic> toJson() => {'index': index, 'note': ?note};
}

class AbilityScore {
  const AbilityScore({required this.score, required this.modifier, this.overridden = false});
  factory AbilityScore.fromJson(Map<String, dynamic> json) => AbilityScore(
    score: jsonInt(json['score']) ?? 10,
    modifier: jsonInt(json['modifier']) ?? 0,
    overridden: jsonBool(json['overridden']),
  );
  final int score;
  final int modifier;
  final bool overridden;
}

class SavingThrow {
  const SavingThrow({required this.value, this.proficient = false});
  factory SavingThrow.fromJson(Map<String, dynamic> json) =>
      SavingThrow(value: jsonInt(json['value']) ?? 0, proficient: jsonBool(json['proficient']));
  final int value;
  final bool proficient;
}

class SheetSkill {
  const SheetSkill({
    required this.index,
    required this.name,
    required this.ability,
    required this.value,
    this.proficient = false,
    this.expertise = false,
  });
  factory SheetSkill.fromJson(Map<String, dynamic> json) => SheetSkill(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    ability: jsonStr(json['ability']),
    value: jsonInt(json['value']) ?? 0,
    proficient: jsonBool(json['proficient']),
    expertise: jsonBool(json['expertise']),
  );
  final String index;
  final String name;
  final String ability;
  final int value;
  final bool proficient;
  final bool expertise;
}

class HitDice {
  const HitDice({
    required this.classIndex,
    required this.die,
    required this.total,
    required this.remaining,
  });
  factory HitDice.fromJson(Map<String, dynamic> json) => HitDice(
    classIndex: jsonStr(json['classIndex']),
    die: jsonInt(json['die']) ?? 0,
    total: jsonInt(json['total']) ?? 0,
    remaining: jsonInt(json['remaining']) ?? 0,
  );
  final String classIndex;
  final int die;
  final int total;
  final int remaining;
}
