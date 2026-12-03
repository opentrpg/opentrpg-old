import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show CharacterItem;
import 'package:opentrpg_core/features/items/ui/effective_item_page.dart'
    show openInventoryItemDetail;

import '../../../l10n/dnd5e_l10n.dart';
import 'combat_support.dart';

Future<void> openCombatItemDetail(
  BuildContext context,
  WidgetRef ref,
  String characterId,
  String itemId,
) async {
  final CharacterItem? item;
  try {
    final inventory = await ref.read(inventoryRepositoryProvider).get(characterId);
    item = inventory.items.where((i) => i.id == itemId).firstOrNull;
  } catch (error) {
    if (context.mounted) showCombatMessage(context, describeCombatError(error, l: context.l5e));
    return;
  }
  if (!context.mounted) return;
  if (item == null) {
    showCombatMessage(context, context.l5e.resourcesItemGone);
    return;
  }
  await openInventoryItemDetail(
    context,
    item,
    campaignId: ref.read(characterControllerProvider(characterId)).value?.campaignId,
  );
}
