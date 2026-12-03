import 'package:opentrpg_core/core/ui/breakdown.dart';

import 'json_support.dart';

enum TriggerEffectKind {
  autoFail,
  autoSucceed,
  repeatDamageDice,
  extraDamage,
  rollTable,
  restoreResource,
  unknown,
}

TriggerEffectKind _effectKind(String value) => switch (value) {
  'AutoFail' => TriggerEffectKind.autoFail,
  'AutoSucceed' => TriggerEffectKind.autoSucceed,
  'RepeatDamageDice' => TriggerEffectKind.repeatDamageDice,
  'ExtraDamage' => TriggerEffectKind.extraDamage,
  'RollTable' => TriggerEffectKind.rollTable,
  'RestoreResource' => TriggerEffectKind.restoreResource,
  _ => TriggerEffectKind.unknown,
};

class SheetTriggerEffect {
  const SheetTriggerEffect({
    required this.kind,
    this.text = '',
    this.dice,
    this.table,
    this.expr,
    this.compareOp,
    this.compareValue,
    this.resource,
    this.amount = 1,
  });
  factory SheetTriggerEffect.fromJson(Map<String, dynamic> json) => SheetTriggerEffect(
    kind: _effectKind(jsonStr(json['kind'])),
    text: jsonStr(json['text']),
    dice: jsonStrOrNull(json['dice']),
    table: jsonStrOrNull(json['table']),
    expr: jsonStrOrNull(json['expr']),
    compareOp: jsonStrOrNull(json['compareOp']),
    compareValue: jsonInt(json['compareValue']),
    resource: jsonStrOrNull(json['resource']),
    amount: jsonInt(json['amount']) ?? 1,
  );
  final TriggerEffectKind kind;
  final String text;
  final String? dice;
  final String? table;
  final String? expr;
  final String? compareOp;
  final int? compareValue;
  final String? resource;
  final int amount;

  bool succeeds(int total) {
    final target = compareValue;
    if (target == null) return true;
    return switch (compareOp) {
      '<' => total < target,
      '>=' => total >= target,
      '>' => total > target,
      '==' => total == target,
      _ => total <= target,
    };
  }
}

const slotSpentEvent = 'slotSpent';

class SheetTrigger {
  const SheetTrigger({
    required this.source,
    required this.whenText,
    this.event = 'targetRoll',
    this.minSlotLevel,
    this.naturalMax,
    this.roll = 'Save',
    this.against = 'Any',
    this.effects = const [],
  });
  factory SheetTrigger.fromJson(Map<String, dynamic> json) => SheetTrigger(
    source: jsonStr(json['source']),
    whenText: jsonStr(json['whenText']),
    event: jsonStr(json['event'], 'targetRoll'),
    minSlotLevel: jsonInt(json['minSlotLevel']),
    naturalMax: jsonInt(json['naturalMax']),
    roll: jsonStr(json['roll']),
    against: jsonStr(json['against']),
    effects: jsonObjects(json['effects'], SheetTriggerEffect.fromJson),
  );
  final String source;
  final String whenText;
  final String event;
  final int? minSlotLevel;
  final int? naturalMax;
  final String roll;
  final String against;
  final List<SheetTriggerEffect> effects;

  bool get isSlotSpent => event == slotSpentEvent;
  bool firesOnSlot(int level) => isSlotSpent && level >= (minSlotLevel ?? 1);
  bool get onAttacks => !isSlotSpent && (against == 'Weapon' || against == 'Any');
  bool get onSpellSaves =>
      !isSlotSpent && roll == 'Save' && (against == 'Spell' || against == 'Any');
}

class SheetSense {
  const SheetSense({required this.value, this.breakdown});
  factory SheetSense.fromJson(Map<String, dynamic> json) => SheetSense(
    value: jsonInt(json['value']) ?? 0,
    breakdown: json['breakdown'] is Map ? ValueBreakdown.fromJson(json['breakdown']) : null,
  );
  final int value;
  final ValueBreakdown? breakdown;
}

Map<String, SheetSense> sheetSenses(Object? value) => {
  for (final e in (jsonMap(value) ?? const <String, dynamic>{}).entries)
    if (e.value is Map) e.key: SheetSense.fromJson(Map<String, dynamic>.from(e.value as Map)),
};

String? damageDiceOnly(String? expression) {
  if (expression == null) return null;
  final dice = RegExp(r'\d+d\d+').allMatches(expression).map((m) => m.group(0)!).toList();
  return dice.isEmpty ? null : dice.join('+');
}
