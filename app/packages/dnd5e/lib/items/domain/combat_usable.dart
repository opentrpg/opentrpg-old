import 'package:opentrpg_core/features/items/data/models.dart';

import '../dnd5e_item.dart';

const _attackKinds = {'attackbonus', 'damagebonus'};

bool isCombatUsable(EffectiveItem item, {bool hasCharges = false}) {
  const combatCategories = {'weapon', 'shield', 'armor', 'consumable'};
  return combatCategories.contains(item.category.toLowerCase()) ||
      hasCharges ||
      item.damage != null ||
      item.armor != null ||
      item.attackBonus != 0 ||
      item.damageBonus != 0 ||
      item.modifiers.any((m) => _attackKinds.contains(m.kind.toLowerCase()) && m.value != 0);
}

bool isCombatUsableItem(CharacterItem item) =>
    isCombatUsable(item.effective, hasCharges: item.charges != null);
