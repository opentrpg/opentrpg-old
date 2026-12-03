import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';

import '../../i18n/glossary.dart';
import '../../items/item_modes.dart';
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
    this.mode,
    this.modes = const [],
    this.switchCost,
    this.switchText,
    this.fromEntity = false,
    this.originalName,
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
    mode: ItemModeRef.maybeFromJson(json['mode']),
    modes: ItemModeRef.listFromJson(json['modes']),
    switchCost: switchCostFromJson(json['switchCost']),
    switchText: jsonStrOrNull(json['switchText']),
    fromEntity: json['source'] == 'entity',
    originalName: jsonStrOrNull(json['originalName']),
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
  final ItemModeRef? mode;
  final List<ItemModeRef> modes;
  final SwitchCost? switchCost;
  final String? switchText;
  final bool fromEntity;
  final String? originalName;
  bool get hasModes => modes.length > 1;
  String get localizedName => usesGlossary(null, translated: originalName != null)
      ? localizedTerm(GlossaryGroup.items, name, capitalize: true)
      : name;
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
    this.uses,
  });
  factory QuickConsumable.fromJson(Map<String, dynamic> json) => QuickConsumable(
    itemId: jsonStr(json['itemId']),
    name: jsonStr(json['name']),
    quantity: jsonInt(json['quantity']) ?? 1,
    charges: jsonInt(json['charges']),
    uses: ElementUses.maybeFromJson(json['uses']),
  );
  final String itemId;
  final String name;
  final int quantity;
  final int? charges;
  final ElementUses? uses;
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
