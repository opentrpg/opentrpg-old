import 'json_readers.dart';

const itemModifierKinds = <String>[
  'AbilityBonus',
  'AbilitySet',
  'SaveBonus',
  'SkillBonus',
  'ArmorClassBonus',
  'AttackBonus',
  'DamageBonus',
  'SpeedBonus',
  'HitPointsMaxBonus',
  'InitiativeBonus',
];

class ItemModifier {
  const ItemModifier({required this.kind, this.target, required this.value});

  factory ItemModifier.fromJson(Map<String, dynamic> json) => ItemModifier(
    kind: jsonStr(json['kind']),
    target: jsonStrOrNull(json['target']),
    value: jsonInt(json['value']) ?? 0,
  );

  static List<ItemModifier> listFromJson(Object? value) =>
      jsonObjects(value, ItemModifier.fromJson);

  final String kind;
  final String? target;
  final int value;

  Map<String, dynamic> toJson() => {'kind': kind, 'target': ?target, 'value': value};

  @override
  bool operator ==(Object other) =>
      other is ItemModifier && other.kind == kind && other.target == target && other.value == value;

  @override
  int get hashCode => Object.hash(kind, target, value);

  @override
  String toString() => 'ItemModifier($kind, $target, $value)';
}
