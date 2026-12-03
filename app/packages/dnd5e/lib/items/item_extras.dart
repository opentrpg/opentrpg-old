import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/domain/catalog_format.dart' show rarityLabel;
import '../i18n/glossary.dart';
import '../l10n/dnd5e_l10n.dart';
import 'dnd5e_item.dart';

class Dnd5eItemExtras extends StatelessWidget {
  const Dnd5eItemExtras({super.key, required this.item});

  final EffectiveItem item;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final damage = item.damage;
    final armorClass = item.armor?.baseAc;
    final labels = [
      if (item.rarity != null) rarityLabel(l, item.rarity),
      if (item.requiresAttunement) l.itemExtrasAttunement,
      if (damage != null) damageWithTypeLabel(damage.dice, damage.type),
      if (armorClass != null) l.itemExtrasArmorClass(armorClass),
    ];
    if (labels.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final label in labels)
          Chip(label: Text(label), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
      ],
    );
  }
}
