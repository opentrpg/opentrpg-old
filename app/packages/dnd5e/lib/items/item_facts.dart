import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/domain/catalog_format.dart';
import '../catalog/ui/detail_widgets.dart' show ModifierLines;
import '../i18n/glossary.dart';
import '../l10n/dnd5e_l10n.dart';
import 'dnd5e_item.dart';

String? _damage(ItemDamage? damage) =>
    damage == null ? null : damageWithTypeLabel(damage.dice, damage.type);

String? _range(Dnd5eLocalizations l, EffectiveItem i) {
  final normal = i.rangeNormal;
  if (normal == null) return null;
  final long = i.rangeLong;
  return long == null ? l.itemFactsRangeNormal(normal) : l.itemFactsRangeNormalLong(normal, long);
}

String? _armorClass(Dnd5eLocalizations l, ItemArmor? armor) {
  final base = armor?.baseAc;
  if (armor == null || base == null) return null;
  if (armor.addDexModifier != true) return '$base';
  final max = armor.maxDexBonus;
  return max == null ? l.itemFactsArmorDex(base) : l.itemFactsArmorDexMax(base, max);
}

List<ItemFact> dnd5eItemFacts(Dnd5eLocalizations l, EffectiveItem i) => [
  (
    label: l.itemFactsRarity,
    value: i.rarity == null ? null : rarityLabel(l, i.rarity),
    fields: ['rarity'],
  ),
  (
    label: l.itemFactsAttunement,
    value: i.requiresAttunement ? l.itemFactsAttunementRequired : null,
    fields: ['requiresAttunement'],
  ),
  (
    label: l.itemFactsWeight,
    value: i.weightLb == null ? null : formatWeightLb(i.weightLb),
    fields: ['weightLb'],
  ),
  (label: l.itemFactsDamage, value: _damage(i.damage), fields: ['damageDice', 'damageType']),
  (
    label: l.itemFactsVersatile,
    value: i.damage?.versatileDice == null ? null : spacedDice(i.damage!.versatileDice!),
    fields: ['versatileDice'],
  ),
  (label: l.itemFactsRange, value: _range(l, i), fields: ['rangeNormal', 'rangeLong']),
  (
    label: l.itemFactsProperties,
    value: i.properties
        .map((p) => localizedTerm(GlossaryGroup.weaponProperties, p, capitalize: true))
        .join(', '),
    fields: ['properties'],
  ),
  (
    label: l.itemFactsArmorClass,
    value: _armorClass(l, i.armor),
    fields: ['armorClassBase', 'addDexModifier', 'maxDexBonus'],
  ),
  (
    label: l.itemFactsMinStrength,
    value: i.armor?.strengthMinimum?.toString(),
    fields: ['strengthMinimum'],
  ),
  (
    label: l.itemFactsStealth,
    value: (i.armor?.stealthDisadvantage ?? false) ? l.itemFactsStealthDisadvantage : null,
    fields: ['stealthDisadvantage'],
  ),
];

ItemModifiersView dnd5eItemModifiers(EffectiveItem i) {
  final modifiers = [
    ...i.modifiers,
    if (i.attackBonus != 0 && !i.modifiers.any((m) => m.kind == 'AttackBonus'))
      ItemModifier(kind: 'AttackBonus', value: i.attackBonus),
    if (i.damageBonus != 0 && !i.modifiers.any((m) => m.kind == 'DamageBonus'))
      ItemModifier(kind: 'DamageBonus', value: i.damageBonus),
  ];
  return (
    view: modifiers.isEmpty ? null : ModifierLines(modifiers),
    fields: const ['modifiers', 'attackBonus', 'damageBonus'],
  );
}
