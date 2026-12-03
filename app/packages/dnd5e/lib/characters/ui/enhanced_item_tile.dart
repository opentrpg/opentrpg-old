import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart' show damageTypeLabel, formatModifier;
import '../models.dart';

class EnhancedItemTile extends StatelessWidget {
  const EnhancedItemTile({super.key, required this.enhancement, this.onEdit});

  final CharacterItemEnhancement enhancement;
  final VoidCallback? onEdit;

  static String _label(Dnd5eLocalizations l, String key) => switch (key) {
    'attack' => l.itemEnhancementsAttack,
    'damage' => l.itemEnhancementsDamageLabel,
    'armorClass' => l.itemEnhancementsArmorClass,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final e = enhancement;
    return Card(
      key: Key('enhanced-item-${e.itemId}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(e.itemName, style: theme.textTheme.titleSmall)),
                if (onEdit != null)
                  IconButton(
                    key: Key('enhanced-item-${e.itemId}-edit'),
                    tooltip: l.itemEnhancementsChange,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
            Text(e.options.map((o) => o.name).join(' · '), style: theme.textTheme.bodyMedium),
            if (e.damageDice != null)
              Text(
                l.itemEnhancementsDamage(
                  '${e.damageDice}${e.damageType == null ? '' : ' ${damageTypeLabel(e.damageType!)}'}',
                ),
                key: Key('enhanced-item-${e.itemId}-damage'),
                style: theme.textTheme.bodySmall,
              ),
            if (e.properties.isNotEmpty)
              Text(
                l.itemEnhancementsProperties(e.properties.join(', ')),
                style: theme.textTheme.bodySmall,
              ),
            if (e.breakdowns.isNotEmpty)
              Wrap(
                spacing: 12,
                children: [
                  for (final entry in e.breakdowns.entries)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${_label(l, entry.key)} ', style: theme.textTheme.bodySmall),
                        StatValue(
                          statKey: 'enhancement.${e.itemId}.${entry.key}',
                          text: formatModifier(entry.value.total),
                          title: l.itemEnhancementsBreakdownTitle(_label(l, entry.key), e.itemName),
                          breakdown: entry.value,
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
