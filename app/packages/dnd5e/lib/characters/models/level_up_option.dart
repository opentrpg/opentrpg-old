import 'package:opentrpg_core/core/requirements/requirement.dart';

import 'character_resource.dart';
import 'json_support.dart';
import 'level_up_plan_parts.dart';
import 'sheet_stats.dart';

class AbilityIncrease {
  const AbilityIncrease({this.amount = 1, this.from = const []});
  factory AbilityIncrease.fromJson(Map<String, dynamic> json) =>
      AbilityIncrease(amount: jsonInt(json['amount']) ?? 1, from: jsonStrings(json['from']));
  final int amount;
  final List<String> from;
  List<String> get options => from.isEmpty ? abilityKeys : from;
  bool get needsPick => options.length > 1;
}

class LevelUpOption {
  const LevelUpOption({
    required this.index,
    required this.name,
    this.description = const [],
    this.prerequisitesText,
    this.eligible = true,
    this.reason,
    this.spellLevel,
    this.spellCategory,
    this.effectsPreview = const [],
    this.abilityIncrease,
    this.damageType,
    this.cost,
    this.requires,
    this.setId,
    this.removeSavingThrows,
    this.skillChoicesDelta = 0,
    this.itemId,
    this.trigger,
    this.requirements = const [],
    this.parent,
    this.originalName,
  });
  factory LevelUpOption.fromJson(Map<String, dynamic> json) {
    final index = jsonStr(json['index']);
    final increase = jsonMap(json['abilityIncrease']);
    final cost = jsonMap(json['cost']);
    final requires = jsonMap(json['requires']);
    return LevelUpOption(
      index: index,
      name: jsonStr(json['name'], index),
      description: jsonStrings(json['description']),
      prerequisitesText: jsonStrOrNull(json['prerequisitesText']),
      eligible: jsonBool(json['eligible'], true),
      reason: jsonStrOrNull(json['reason']),
      spellLevel: jsonInt(json['spellLevel']),
      spellCategory: jsonStrOrNull(json['spellCategory']),
      effectsPreview: jsonObjects(json['effectsPreview'], EffectPreview.fromJson),
      abilityIncrease: increase == null ? null : AbilityIncrease.fromJson(increase),
      damageType: jsonStrOrNull(json['damageType']),
      cost: cost == null ? null : OptionCost.fromJson(cost),
      requires: requires == null
          ? null
          : (choiceKey: jsonStr(requires['choiceKey']), index: jsonStr(requires['index'])),
      setId: jsonStrOrNull(json['setId']),
      removeSavingThrows: jsonMap(json['removeSavingThrows']) == null
          ? null
          : RemoveSavingThrows.fromJson(jsonMap(json['removeSavingThrows'])!),
      skillChoicesDelta: jsonInt(json['skillChoicesDelta']) ?? 0,
      itemId: jsonStrOrNull(json['itemId']),
      trigger: triggerFromJson(json['trigger']),
      requirements: requirementsFromJson(json['requirements']),
      parent: jsonStrOrNull(json['parent']),
      originalName: jsonStrOrNull(json['originalName']),
    );
  }
  final String? trigger;
  final String? parent;
  final String? originalName;
  final List<Requirement> requirements;
  bool get availableNow => eligible && isAvailableNow(requirements);
  final String? itemId;
  final RemoveSavingThrows? removeSavingThrows;
  final int skillChoicesDelta;
  final String? setId;
  final String index;
  final String name;
  final List<String> description;
  final String? prerequisitesText;
  final OptionCost? cost;
  final ({String choiceKey, String index})? requires;
  final String? damageType;
  final bool eligible;
  final String? reason;
  final int? spellLevel;
  final String? spellCategory;
  final List<EffectPreview> effectsPreview;
  final AbilityIncrease? abilityIncrease;
}

class RemoveSavingThrows {
  const RemoveSavingThrows({required this.choose, this.from = const []});
  factory RemoveSavingThrows.fromJson(Map<String, dynamic> json) =>
      RemoveSavingThrows(choose: jsonInt(json['choose']) ?? 0, from: jsonStrings(json['from']));
  final int choose;
  final List<String> from;
  bool get asks => from.length != choose;
}

const replacementKeyPrefix = 'replace.';
