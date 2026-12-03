import 'beast_json.dart';

class BeastRechargeRoll {
  const BeastRechargeRoll({required this.dice, required this.min});

  factory BeastRechargeRoll.fromJson(Map<String, dynamic> json) =>
      BeastRechargeRoll(dice: beastStr(json['dice']), min: beastInt(json['min']) ?? 0);

  final String dice;
  final int min;

  int? get sides => int.tryParse(dice.substring(dice.indexOf('d') + 1));
}

class BeastUsage {
  const BeastUsage({this.max, this.recharge, this.rechargeRoll});

  static BeastUsage? maybeFromJson(Object? value) => value is Map
      ? BeastUsage(
          max: beastInt(value['max']),
          recharge: beastStrOrNull(value['recharge']),
          rechargeRoll: value['rechargeRoll'] is Map
              ? BeastRechargeRoll.fromJson(beastMap(value['rechargeRoll']))
              : null,
        )
      : null;

  final int? max;
  final String? recharge;
  final BeastRechargeRoll? rechargeRoll;
}
