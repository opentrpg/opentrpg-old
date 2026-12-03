import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/domain/catalog_format.dart';
import '../catalog/ui/detail_widgets.dart' show ModifierLines;
import '../i18n/glossary.dart';
import '../l10n/dnd5e_l10n.dart';
import '../catalog/data/json_readers.dart' show jsonStrOrNull;
import 'dnd5e_item.dart';
import 'item_mode_labels.dart';
import 'item_modes.dart';

String? _damage(ItemDamage? damage) =>
    damage == null ? null : damageWithTypeLabel(damage.dice, damage.type);

String? _range(Dnd5eLocalizations l, int? normal, int? long) {
  if (normal == null) return null;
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
    value: i.weight == null ? null : formatWeightLb(i.weight),
    fields: ['weight'],
  ),
  (label: l.itemFactsDamage, value: _damage(i.damage), fields: ['damage']),
  (
    label: l.itemFactsVersatile,
    value: i.damage?.versatileDice == null ? null : spacedDice(i.damage!.versatileDice!),
    fields: ['damage'],
  ),
  (label: l.itemFactsRange, value: _range(l, i.rangeNormal, i.rangeLong), fields: ['range']),
  (
    label: l.itemFactsProperties,
    value: i.properties.map(_property).join(', '),
    fields: ['properties'],
  ),
  (label: l.itemFactsArmorClass, value: _armorClass(l, i.armor), fields: ['armor']),
  (label: l.itemFactsMinStrength, value: i.armor?.strengthMinimum?.toString(), fields: ['armor']),
  (
    label: l.itemFactsStealth,
    value: (i.armor?.stealthDisadvantage ?? false) ? l.itemFactsStealthDisadvantage : null,
    fields: ['armor'],
  ),
  ...dnd5eModeFacts(l, i.system),
];

String _property(String p) => localizedTerm(GlossaryGroup.weaponProperties, p, capitalize: true);

String _modeSummary(Dnd5eLocalizations l, ItemModeOption mode) {
  final w = mode.weapon;
  return [
    ?_damage(w.damage),
    if (w.damage?.versatileDice case final dice?) '${l.itemFactsVersatile} ${spacedDice(dice)}',
    ?_range(l, w.rangeNormal, w.rangeLong),
    ...w.properties.map(_property),
    if (mode.requires.isNotEmpty)
      l.itemFactsModeRequires(
        [for (final e in mode.requires.entries) '${abilityLabel(l, e.key)} ${e.value}'].join(', '),
      ),
  ].join(' · ');
}

List<ItemFact> dnd5eModeFacts(Dnd5eLocalizations l, Map<String, dynamic> system) {
  final set = ItemModeSet.maybeFromJson(system);
  if (set == null) return const [];
  return [
    (
      label: l.itemFactsMode,
      value: set.active(jsonStrOrNull(system['activeMode'])).name,
      fields: ['modes'],
    ),
    for (final mode in set.modes)
      (
        label: [mode.name, ?mode.originalName].join(' · '),
        value: _modeSummary(l, mode),
        fields: ['modes'],
      ),
    (
      label: l.itemFactsModeSwitch,
      value: switchCostLabel(l, set.switchCost, set.switchText),
      fields: ['modes'],
    ),
  ];
}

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
