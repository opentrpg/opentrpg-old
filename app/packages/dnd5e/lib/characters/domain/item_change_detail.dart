import 'package:opentrpg_core/core/characters/change_detail.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show ItemOverrides;
import 'package:opentrpg_core/features/items/domain/items_format.dart';

import '../../catalog/data/json_readers.dart';
import '../../catalog/domain/item_modifier_format.dart';
import '../../items/dnd5e_item.dart';
import '../../items/money_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import 'character_format.dart';

int? scoreAsInt(Object? value) => value is num ? value.toInt() : int.tryParse('$value');

ItemChangeDetail describeItemChange(
  Dnd5eLocalizations l,
  Map<String, dynamic> payload,
  Map<String, dynamic>? before,
) {
  final overrides = ItemOverrides.fromJson(payload['overrides']);
  final template = before?['template'] is Map
      ? Map<String, dynamic>.from(before!['template'] as Map)
      : null;
  final templateSystem = jsonMap(template?['system']) ?? const <String, dynamic>{};
  final name = overrides.name ?? (template?['name'] as String?) ?? l.changeDetailsItemName;
  final lines = <PayloadLine>[];
  void add(String label, Object? value) {
    if (value == null) return;
    final text = value is List ? value.join(', ') : '$value';
    if (text.isEmpty) return;
    lines.add((label: label, value: text));
  }

  final templateDamage = jsonMap(templateSystem['damage']);
  final templateArmor = jsonMap(templateSystem['armor']);
  if (template != null) add(l.changeDetailsCatalogItem, template['name']);
  add(l.changeDetailsCategory, overrides.category ?? template?['category']);
  final damageDice = overrides.damageDice ?? templateDamage?['dice'];
  if (damageDice != null) {
    final type = overrides.damageType ?? _nameOf(templateDamage?['type']);
    add(l.changeDetailsDamage, type == null ? damageDice : '$damageDice ${damageTypeLabel(type)}');
  }
  final armorBase = overrides.armorClassBase ?? templateArmor?['base'];
  if (armorBase != null) add(l.changeDetailsArmorClass, armorBase);
  add(l.changeDetailsProperties, overrides.properties ?? templateSystem['properties']);
  if (overrides.attackBonus case final bonus?) {
    add(l.changeDetailsAttackBonus, formatModifier(bonus));
  }
  if (overrides.damageBonus case final bonus?) {
    add(l.changeDetailsDamageBonus, formatModifier(bonus));
  }
  if (overrides.requiresAttunement ?? (templateSystem['requiresAttunement'] == true)) {
    add(l.changeDetailsAttunement, l.changeDetailsRequiresAttunement);
  }
  final weight = overrides.weight ?? template?['weight'];
  if (weight is num) add(l.changeDetailsWeight, '${formatPlainNumber(weight.toDouble())} lb');
  final cost = scoreAsInt(template?['cost']);
  if (cost != null) add(l.changeDetailsCatalogPrice, formatMoney(cost));
  final description = overrides.description ?? _stringList(template?['description']);
  if (description != null && description.isNotEmpty) {
    add(l.changeDetailsDescription, description.join(' '));
  }
  final effects = overrides.effects;
  if (effects != null && effects.isNotEmpty) add(l.changeDetailsEffects, effects);

  final modifiers =
      overrides.modifiers ??
      (template == null
          ? const <ItemModifier>[]
          : ItemModifier.listFromJson(templateSystem['modifiers']));
  return ItemChangeDetail(
    name: name,
    quantity: scoreAsInt(payload['quantity']) ?? 1,
    custom: payload['templateId'] == null || !overrides.isEmpty,
    lines: lines,
    modifiers: [for (final m in modifiers) describeItemModifier(l, m)],
  );
}

String? _nameOf(Object? value) => switch (value) {
  final String s => s,
  final Map m => m['name'] as String? ?? m['index'] as String?,
  _ => null,
};

List<String>? _stringList(Object? value) => value is List
    ? [for (final v in value) '$v']
    : value is String
    ? [value]
    : null;
