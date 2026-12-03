import '../../../core/systems/game_system_ui.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show CharacterDetail;
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../l10n/core_l10n.dart';
import '../../session/data/session_controllers.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import 'effective_item_page.dart';
import 'item_feedback.dart';
import 'item_notes_dialog.dart';
import 'quantity_dialog.dart';
import 'remove_item_dialog.dart';
import 'sell_dialog.dart';

enum InventoryItemAction { equip, attune, use, notes, detail, sell, giveBack, remove }

Future<void> handleInventoryItemAction(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CharacterItem item,
  InventoryItemAction action,
) async {
  final l = context.l10n;
  InventoryController controller() => ref.read(inventoryControllerProvider(character.id).notifier);
  switch (action) {
    case InventoryItemAction.equip:
      await runItemAction(
        context,
        () => controller().patch(item.id, InventoryPatch(equipped: !item.equipped)),
        success: item.equipped ? l.inventoryUnequipped : l.inventoryEquippedDone,
        errors: {400: l.inventoryCannotEquip},
      );
    case InventoryItemAction.attune:
      final system = ref.read(campaignSystemUiProvider(character.campaignId));
      if (system.isBound(item)) {
        await runItemAction(
          context,
          () => controller().patch(
            item.id,
            InventoryPatch(system: system.bindingPatch(bound: false)),
          ),
          success: system.bindingLabel(BindingText.unbound),
        );
      } else {
        await system.openAttunement(context, character.id, item);
      }
    case InventoryItemAction.use:
      await runItemAction(
        context,
        () => controller().use(item.id),
        success: l.inventoryUsed(item.effective.name),
        errors: {400: l.inventoryCannotUse},
      );
    case InventoryItemAction.notes:
      final notes = await showDialog<String>(
        context: context,
        builder: (_) => ItemNotesDialog(initial: item.notes ?? ''),
      );
      if (notes == null || !context.mounted) return;
      await runItemAction(
        context,
        () => controller().patch(item.id, InventoryPatch(notes: notes)),
        success: l.inventoryNotesSaved,
      );
    case InventoryItemAction.detail:
      await openInventoryItemDetail(context, item, campaignId: character.campaignId);
    case InventoryItemAction.sell:
      await showDialog<void>(
        context: context,
        builder: (_) => SellDialog(character: character, item: item),
      );
    case InventoryItemAction.giveBack:
      final quantity = await showQuantityDialog(
        context,
        title: l.inventoryGiveBackTitle,
        message: l.inventoryGiveBackMessage(item.effective.name),
        max: item.quantity,
        confirmLabel: l.inventoryGiveBackConfirm,
      );
      if (quantity == null || !context.mounted) return;
      final stash = stashControllerProvider(character.campaignId);
      final keepAlive = ProviderScope.containerOf(context).listen(stash, (_, _) {});
      try {
        await runItemAction(
          context,
          () => ref
              .read(stash.notifier)
              .giveBack(characterId: character.id, characterItemId: item.id, quantity: quantity),
          success: l.inventoryGivenBack,
        );
      } finally {
        keepAlive.close();
      }
    case InventoryItemAction.remove:
      final quantity = await showDialog<int>(
        context: context,
        builder: (_) => RemoveItemDialog(item: item),
      );
      if (quantity == null || !context.mounted) return;
      await runWrite(
        context,
        () => controller().remove(item.id, quantity: quantity == item.quantity ? null : quantity),
        applied: l.inventoryRemoved,
        gm: ref.readGm(context, character.campaignId),
      );
  }
}
