import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';

import 'json_support.dart';

enum CounterActionTiming {
  action('Action'),
  bonusAction('BonusAction'),
  reaction('Reaction'),
  free('Free');

  const CounterActionTiming(this.apiValue);
  final String apiValue;

  static CounterActionTiming? fromApi(Object? value) {
    for (final t in values) {
      if (t.apiValue == value) return t;
    }
    return null;
  }
}

class CounterAction {
  const CounterAction({
    required this.key,
    required this.name,
    required this.counter,
    required this.add,
    required this.expr,
    required this.min,
    required this.max,
    this.timing,
    this.uses,
    this.originalName,
  });
  factory CounterAction.fromJson(Map<String, dynamic> json) {
    final min = jsonInt(json['min']) ?? 0;
    return CounterAction(
      key: jsonStr(json['key']),
      name: jsonStr(json['name']),
      counter: jsonStr(json['counter']),
      add: jsonStr(json['add']),
      expr: jsonStr(json['expr'], jsonStr(json['add'])),
      min: min,
      max: jsonInt(json['max']) ?? min,
      timing: CounterActionTiming.fromApi(json['timing']),
      uses: ElementUses.maybeFromJson(json['uses']),
      originalName: jsonStrOrNull(json['originalName']),
    );
  }

  final String key;
  final String name;
  final String? originalName;
  final String counter;
  final String add;
  final String expr;
  final int min;
  final int max;
  final CounterActionTiming? timing;
  final ElementUses? uses;

  bool get needsRoll => min != max;
  bool get exhausted => uses != null && uses!.current <= 0;
}

class CounterActionResult {
  const CounterActionResult({
    required this.key,
    required this.counter,
    required this.value,
    required this.total,
    required this.dice,
    required this.character,
  });
  factory CounterActionResult.fromJson(Map<String, dynamic> json) => CounterActionResult(
    key: jsonStr(json['key']),
    counter: jsonStr(json['counter']),
    value: jsonInt(json['value']) ?? 0,
    total: jsonInt(json['total']) ?? 0,
    dice: jsonStr(json['dice']),
    character: CharacterDetail.fromJson(jsonMap(json['character']) ?? const {}),
  );

  final String key;
  final String counter;
  final int value;
  final int total;
  final String dice;
  final CharacterDetail character;
}
