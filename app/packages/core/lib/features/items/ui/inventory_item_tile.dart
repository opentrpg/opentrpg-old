import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';

import '../../../core/characters/models.dart' show CharacterDetail;
import '../../../core/systems/system_registry.dart';
import '../../../core/requirements/recharge.dart';
import '../../../core/theme/row_icon.dart';
import '../../../core/theme/styled_card.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/models.dart';
import '../domain/items_format.dart';
import 'effective_item_page.dart';
import 'inventory_item_actions.dart';

class InventoryItemTile extends ConsumerWidget {
  const InventoryItemTile({super.key, required this.character, required this.item});

  final CharacterDetail character;
  final CharacterItem item;

  Future<void> _act(BuildContext context, WidgetRef ref, InventoryItemAction action) =>
      handleInventoryItemAction(context, ref, character, item, action);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final system = ref.watch(campaignSystemUiProvider(character.campaignId));
    final e = item.effective;
    final bound = system.isBound(item);
    final lock = system.itemLock(item);
    final campaign = ref.watch(campaignDetailControllerProvider(character.campaignId)).value;
    final canGiveBack =
        campaign != null &&
        !bound &&
        lock == null &&
        (campaign.myRole.isAtLeastDm || campaign.playersCanTakeFromStash);
    final chips = <Widget>[
      if (item.equipped) InventoryChip(l.inventoryChipEquipped),
      if (lock != null) InventoryChip(lock, key: Key('inv-lock-${item.id}')),
      if (bound) InventoryChip(system.bindingLabel(BindingText.chip)),
      if (item.uses case final uses?)
        InventoryChip(elementUsesLabel(l, uses), key: Key('inv-uses-${item.id}'))
      else if (item.charges != null)
        InventoryChip(l.inventoryChipCharges(item.charges!, item.chargesMax ?? item.charges!)),
      for (final (i, tag) in system.inventoryItemTags(item).indexed)
        InventoryChip(tag, key: Key('inv-tag-${item.id}-$i')),
    ];
    return StyledCard(
      key: Key('inv-item-${item.id}'),
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        onTap: () => _act(context, ref, InventoryItemAction.detail),
        leading: RowIcon(system.itemCategoryIcon(e.category, subcategory: e.subcategory)),
        title: Row(
          children: [
            Flexible(child: Text(system.itemDisplayName(e.name), overflow: TextOverflow.ellipsis)),
            if (item.isMarked) ...[
              const SizedBox(width: 6),
              KeyedSubtree(
                key: Key('inv-mark-${item.id}'),
                child: OverrideBadge(
                  tooltip: item.hasOverrides ? l.inventoryBadgeOverridden : l.inventoryBadgeCustom,
                ),
              ),
            ],
          ],
        ),
        subtitle: Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(system.itemCategoryLabel(e.category), style: theme.textTheme.bodySmall),
            if (chips.isNotEmpty)
              Wrap(
                key: Key('inv-chips-${item.id}'),
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: chips,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '×${item.quantity}',
              key: Key('inv-qty-${item.id}'),
              style: (theme.textTheme.bodyLarge ?? const TextStyle()).merge(AppTypography.numeric),
            ),
            PopupMenuButton<InventoryItemAction>(
              key: Key('inv-menu-${item.id}'),
              onSelected: (action) => _act(context, ref, action),
              itemBuilder: (_) => [
                if (system.canEquip(e) && lock == null)
                  PopupMenuItem(
                    value: InventoryItemAction.equip,
                    child: Text(item.equipped ? l.inventoryMenuUnequip : l.inventoryMenuEquip),
                  ),
                if (system.requiresBinding(e) || bound)
                  PopupMenuItem(
                    value: InventoryItemAction.bind,
                    child: Text(system.bindingLabel(bound ? BindingText.unbind : BindingText.bind)),
                  ),
                if (canUse(item))
                  PopupMenuItem(value: InventoryItemAction.use, child: Text(l.inventoryMenuUse)),
                PopupMenuItem(value: InventoryItemAction.notes, child: Text(l.inventoryMenuNotes)),
                PopupMenuItem(
                  value: InventoryItemAction.detail,
                  child: Text(l.inventoryMenuDetail),
                ),
                if (lock == null)
                  PopupMenuItem(value: InventoryItemAction.sell, child: Text(l.inventoryMenuSell)),
                if (canGiveBack)
                  PopupMenuItem(
                    key: const Key('inv-give-back'),
                    value: InventoryItemAction.giveBack,
                    child: Text(l.inventoryGiveBackTitle),
                  ),
                if (lock == null)
                  PopupMenuItem(value: InventoryItemAction.remove, child: Text(l.itemsRemove)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InventoryChip extends StatelessWidget {
  const InventoryChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) =>
      Chip(label: Text(label), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero);
}
