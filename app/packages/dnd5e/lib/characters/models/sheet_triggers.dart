import 'package:opentrpg_core/core/ui/breakdown.dart';

import 'json_support.dart';

enum TriggerEffectKind { autoFail, autoSucceed, repeatDamageDice, extraDamage, unknown }

TriggerEffectKind _effectKind(String value) => switch (value) {
  'AutoFail' => TriggerEffectKind.autoFail,
  'AutoSucceed' => TriggerEffectKind.autoSucceed,
  'RepeatDamageDice' => TriggerEffectKind.repeatDamageDice,
  'ExtraDamage' => TriggerEffectKind.extraDamage,
  _ => TriggerEffectKind.unknown,
};

class SheetTriggerEffect {
  const SheetTriggerEffect({required this.kind, this.text = '', this.dice});
  factory SheetTriggerEffect.fromJson(Map<String, dynamic> json) => SheetTriggerEffect(
    kind: _effectKind(jsonStr(json['kind'])),
    text: jsonStr(json['text']),
    dice: jsonStrOrNull(json['dice']),
  );
  final TriggerEffectKind kind;
  final String text;
  final String? dice;
}

class SheetTrigger {
  const SheetTrigger({
    required this.source,
    required this.whenText,
    this.naturalMax,
    this.roll = 'Save',
    this.against = 'Any',
    this.effects = const [],
  });
  factory SheetTrigger.fromJson(Map<String, dynamic> json) => SheetTrigger(
    source: jsonStr(json['source']),
    whenText: jsonStr(json['whenText']),
    naturalMax: jsonInt(json['naturalMax']),
    roll: jsonStr(json['roll']),
    against: jsonStr(json['against']),
    effects: jsonObjects(json['effects'], SheetTriggerEffect.fromJson),
  );
  final String source;
  final String whenText;
  final int? naturalMax;
  final String roll;
  final String against;
  final List<SheetTriggerEffect> effects;

  bool get onAttacks => against == 'Weapon' || against == 'Any';
  bool get onSpellSaves => roll == 'Save' && (against == 'Spell' || against == 'Any');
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
