import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/requirements/recharge.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_item_detail.dart';
import 'combat_rows.dart';
import 'combat_support.dart';

class ConsumablesSection extends ConsumerWidget {
  const ConsumablesSection({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  Future<void> _use(BuildContext context, WidgetRef ref, QuickConsumable item) async {
    final l = context.l5e;
    final inventory = ref.read(inventoryRepositoryProvider);
    await runCombat(context, () async {
      await inventory.use(character.id, item.itemId);
      if (context.mounted) ref.invalidate(inventoryControllerProvider(character.id));
      await ref.read(characterControllerProvider(character.id).notifier).reload();
    }, success: l.resourcesUsed(item.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final items = character.combat.quickConsumables;
    if (items.isEmpty) return const SizedBox.shrink();
    return CombatGroup(
      key: const Key('combat-consumables'),
      title: l.resourcesConsumables,
      children: [
        for (final item in items)
          CombatActionRow(
            key: Key('consumable-${item.itemId}'),
            icon: AppIcons.itemConsumable,
            title: item.name,
            subtitle: switch (item) {
              QuickConsumable(:final uses?) => elementUsesLabel(context.l10n, uses),
              QuickConsumable(:final charges?) => l.resourcesQuantityCharges(
                item.quantity,
                charges,
              ),
              _ => l.resourcesQuantity(item.quantity),
            },
            info: DetailInfoButton(
              key: Key('detail-item-${item.itemId}'),
              onPressed: () => openCombatItemDetail(context, ref, character.id, item.itemId),
            ),
            action: FilledButton.tonal(
              key: Key('consumable-use-${item.itemId}'),
              style: tonalButtonStyle(context),
              onPressed: canEdit ? () => _use(context, ref, item) : null,
              child: Text(l.resourcesUse),
            ),
          ),
      ],
    );
  }
}
