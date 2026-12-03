import 'package:opentrpg_core/core/requirements/recharge.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'json_support.dart';
import 'resource_spend.dart';
import 'resource_timing.dart';
import 'sheet_enums.dart';

class CharacterResource {
  const CharacterResource({
    required this.id,
    this.key,
    required this.name,
    required this.max,
    required this.used,
    required this.recharge,
    this.isAuto = false,
    this.rollOnRest,
    this.rolls = const [],
    this.rollsPending = false,
    this.dice,
    this.source,
    this.breakdown,
    this.options = const [],
    this.rechargeRoll,
    this.sourceKind,
    this.sourceIndex,
    this.sourceDescription,
    this.rechargeText,
    this.timing = ResourceTiming.any,
    this.allows = const [],
    this.diceBreakdown,
    this.regain,
    this.spend,
    this.playerRestore = false,
    this.originalName,
    this.language,
  });
  factory CharacterResource.fromJson(Map<String, dynamic> json) {
    final roll = jsonMap(json['rollOnRest']);
    final rechargeRoll = jsonMap(json['rechargeRoll']);
    return CharacterResource(
      id: jsonStr(json['id']),
      key: jsonStrOrNull(json['key']),
      name: jsonStr(json['name']),
      max: jsonInt(json['max']) ?? 0,
      used: jsonInt(json['used']) ?? 0,
      recharge: Recharge.fromApi(json['recharge']),
      isAuto: jsonBool(json['isAuto']),
      rollOnRest: roll == null ? null : RollOnRest.fromJson(roll),
      rolls: [for (final r in (json['rolls'] as List? ?? const [])) ?jsonInt(r)],
      rollsPending: jsonBool(json['rollsPending']),
      dice: jsonStrOrNull(json['dice']),
      source: jsonStrOrNull(json['source']),
      breakdown: ValueBreakdown.maybeFromJson(json['breakdown']),
      options: jsonObjects(json['options'], CharacterOptionCost.fromJson),
      rechargeRoll: rechargeRoll == null ? null : RechargeRoll.fromJson(rechargeRoll),
      sourceKind: jsonStrOrNull(json['sourceKind']),
      sourceIndex: jsonStrOrNull(json['sourceIndex']),
      sourceDescription: jsonStrOrNull(json['sourceDescription']),
      rechargeText: jsonStrOrNull(json['rechargeText']),
      timing: ResourceTiming.fromApi(json['timing']),
      allows: ResourceAllowance.listFromApi(json['allows']),
      diceBreakdown: DiceBreakdown.maybeFromJson(json['diceBreakdown']),
      regain: jsonStrOrNull(json['regain']),
      spend: ResourceSpend.maybeFromJson(json['spend']),
      playerRestore: jsonBool(json['playerRestore']),
      originalName: jsonStrOrNull(json['originalName']),
      language: jsonStrOrNull(json['language']),
    );
  }
  final String? sourceKind;
  final String? sourceIndex;
  final String? sourceDescription;
  final RechargeRoll? rechargeRoll;
  final List<CharacterOptionCost> options;
  final String? dice;
  final String? source;
  final ValueBreakdown? breakdown;
  final RollOnRest? rollOnRest;
  final List<int> rolls;
  final bool rollsPending;
  final String id;
  final String? key;
  final String name;
  final int max;
  final int used;
  final Recharge recharge;
  final String? rechargeText;
  final ResourceTiming timing;
  final List<ResourceAllowance> allows;
  final DiceBreakdown? diceBreakdown;
  final String? regain;
  final ResourceSpend? spend;
  final bool playerRestore;
  final bool isAuto;
  final String? originalName;
  final String? language;

  String rechargeLabel(CoreLocalizations l) => rechargeLabelOf(l, recharge.apiValue, rechargeText);

  String rechargePhrase(CoreLocalizations l) =>
      recharge == Recharge.custom && (rechargeText?.isNotEmpty ?? false)
      ? rechargeText!
      : recharge.labelOf(l).toLowerCase();
}

class RechargeRoll {
  const RechargeRoll({required this.dice, required this.min});
  factory RechargeRoll.fromJson(Map<String, dynamic> json) =>
      RechargeRoll(dice: jsonStr(json['dice'], 'd6'), min: jsonInt(json['min']) ?? 1);
  final String dice;
  final int min;
  int get faces => int.tryParse(dice.replaceFirst('d', '')) ?? 6;
  String get label => '$dice ≥ $min';
}

class OptionCost {
  const OptionCost({required this.resource, required this.resourceName, required this.amount});
  factory OptionCost.fromJson(Map<String, dynamic> json) {
    final resource = jsonStr(json['resource']);
    return OptionCost(
      resource: resource,
      resourceName: jsonStr(json['resourceName'], resource),
      amount: jsonInt(json['amount']) ?? 1,
    );
  }
  final String resource;
  final String resourceName;
  final int amount;
  String get label => '$amount $resourceName';
}

class CharacterOptionCost {
  const CharacterOptionCost({
    required this.index,
    required this.name,
    required this.resource,
    required this.resourceName,
    required this.amount,
  });
  factory CharacterOptionCost.fromJson(Map<String, dynamic> json) {
    final index = jsonStr(json['index']);
    final resource = jsonStr(json['resource']);
    return CharacterOptionCost(
      index: index,
      name: jsonStr(json['name'], index),
      resource: resource,
      resourceName: jsonStr(json['resourceName'], resource),
      amount: jsonInt(json['amount']) ?? 1,
    );
  }
  final String index;
  final String name;
  final String resource;
  final String resourceName;
  final int amount;
  String get label => '$amount $resourceName';
}

class RollOnRest {
  const RollOnRest({required this.dice, this.count = 1, this.rest = 'long'});
  factory RollOnRest.fromJson(Map<String, dynamic> json) => RollOnRest(
    dice: jsonStr(json['dice'], 'd20'),
    count: jsonInt(json['count']) ?? 1,
    rest: jsonStr(json['rest'], 'long'),
  );
  final String dice;
  final int count;
  final String rest;
  int get sides => int.tryParse(dice.toLowerCase().replaceAll('d', '')) ?? 20;
}
