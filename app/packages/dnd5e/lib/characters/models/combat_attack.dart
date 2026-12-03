import 'package:opentrpg_core/core/ui/breakdown.dart';

import '../../i18n/glossary.dart';
import 'json_support.dart';

class PowerAttack {
  const PowerAttack({required this.attackPenalty, required this.damageBonus, required this.source});
  static PowerAttack? maybeFromJson(Object? json) {
    if (json is! Map) return null;
    final penalty = jsonInt(json['attackPenalty']);
    final damage = jsonInt(json['damageBonus']);
    if (penalty == null || damage == null) return null;
    return PowerAttack(
      attackPenalty: penalty,
      damageBonus: damage,
      source: jsonStr(json['source']),
    );
  }

  final int attackPenalty;
  final int damageBonus;
  final String source;
  String get label => '−$attackPenalty/+$damageBonus';
}

class CombatAttack {
  const CombatAttack({
    this.itemId,
    required this.name,
    this.attackBonus = 0,
    this.damage = '',
    this.damageType = '',
    this.versatileDamage,
    this.range,
    this.properties = const [],
    this.notes,
    this.attackBreakdown,
    this.damageBreakdown,
    this.criticalRange = 20,
    this.criticalRangeSource,
    this.warnings = const [],
    this.natural = false,
    this.powerAttack,
  });
  factory CombatAttack.fromJson(Map<String, dynamic> json) => CombatAttack(
    itemId: jsonStrOrNull(json['itemId']),
    name: jsonStr(json['name']),
    attackBonus: jsonInt(json['attackBonus']) ?? 0,
    damage: jsonStr(json['damage']),
    damageType: jsonStr(json['damageType']),
    versatileDamage: jsonStrOrNull(json['versatileDamage']),
    range: jsonStrOrNull(json['range']),
    properties: [for (final p in (json['properties'] as List? ?? const [])) jsonStr(p)],
    notes: jsonStrOrNull(json['notes']),
    attackBreakdown: ValueBreakdown.maybeFromJson(json['attackBreakdown']),
    damageBreakdown: ValueBreakdown.maybeFromJson(json['damageBreakdown']),
    criticalRange: jsonInt(json['criticalRange']) ?? 20,
    criticalRangeSource: jsonStrOrNull(json['criticalRangeSource']),
    warnings: [for (final w in (json['warnings'] as List? ?? const [])) jsonStr(w)],
    natural: json['natural'] == true,
    powerAttack: PowerAttack.maybeFromJson(json['powerAttack']),
  );
  final String? itemId;
  final String name;
  final int attackBonus;
  final String damage;
  final String damageType;
  final String? versatileDamage;
  final String? range;
  final List<String> properties;
  final String? notes;
  final ValueBreakdown? attackBreakdown;
  final ValueBreakdown? damageBreakdown;
  final int criticalRange;
  final String? criticalRangeSource;
  final List<String> warnings;
  final bool natural;
  final PowerAttack? powerAttack;
  String get localizedName => localizedTerm(GlossaryGroup.items, name, capitalize: true);
  bool hasProperty(String property) =>
      properties.any((p) => p.toLowerCase() == property.toLowerCase());
  bool get isRanged =>
      hasProperty('ammunition') || ((range?.contains('/') ?? false) && !hasProperty('thrown'));
}

class QuickConsumable {
  const QuickConsumable({
    required this.itemId,
    required this.name,
    this.quantity = 1,
    this.charges,
  });
  factory QuickConsumable.fromJson(Map<String, dynamic> json) => QuickConsumable(
    itemId: jsonStr(json['itemId']),
    name: jsonStr(json['name']),
    quantity: jsonInt(json['quantity']) ?? 1,
    charges: jsonInt(json['charges']),
  );
  final String itemId;
  final String name;
  final int quantity;
  final int? charges;
}

class ClassPanel {
  const ClassPanel({required this.classIndex, this.level = 1, this.data = const {}});
  factory ClassPanel.fromJson(Map<String, dynamic> json) => ClassPanel(
    classIndex: jsonStr(json['classIndex']),
    level: jsonInt(json['level']) ?? 1,
    data: jsonMap(json['data']) ?? const {},
  );
  final String classIndex;
  final int level;
  final Map<String, dynamic> data;
}

class OnceSinceLongRest {
  const OnceSinceLongRest({required this.key, required this.name, this.used = false});
  factory OnceSinceLongRest.fromJson(Map<String, dynamic> json) => OnceSinceLongRest(
    key: jsonStr(json['key']),
    name: jsonStr(json['name'], jsonStr(json['key'])),
    used: jsonBool(json['used']),
  );
  final String key;
  final String name;
  final bool used;
}
