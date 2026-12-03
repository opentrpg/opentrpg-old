import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import 'item_feedback.dart';
import 'shop_dialogs.dart';

Future<String?> buyFromShop(
  BuildContext context,
  WidgetRef ref, {
  required ShopController shop,
  required String campaignId,
  required ShopItem item,
  required CharacterSummary? buyer,
}) async {
  final l = context.l10n;
  if (buyer == null) {
    showAppMessage(context, l.shopNoCharacters);
    return null;
  }
  final choice = await showDialog<BuyChoice>(
    context: context,
    builder: (_) => BuyDialog(item: item, characters: [buyer]),
  );
  if (choice == null || !context.mounted) return null;
  final messenger = ScaffoldMessenger.of(context);
  TradeResult? result;
  final done = await runItemAction(
    context,
    () async {
      result = await shop.buy(
        characterId: choice.characterId,
        shopItemId: item.id,
        quantity: choice.quantity,
      );
    },
    errors: {
      400: l.buyErrorFunds,
      403: l.buyErrorNotYours,
      404: l.shopMissing,
      409: l.shopClosedNotice,
    },
  );
  if (!done || !context.mounted) return null;
  final total = result?.transaction.totalCp ?? item.priceCp * choice.quantity;
  showAppMessageWith(
    messenger,
    l.buyDone(
      item.effective.name,
      choice.quantity,
      ref.read(campaignSystemUiProvider(campaignId)).formatPrice(total),
    ),
  );
  return choice.characterId;
}

Future<void> setShopOpen(BuildContext context, ShopController shop, bool open) => runItemAction(
  context,
  () => shop.edit(ShopPatch(isOpen: open)),
  success: open ? context.l10n.shopOpened : context.l10n.shopClosedDone,
);

Future<void> editShop(BuildContext context, ShopController controller, Shop shop) async {
  final data = await showDialog<ShopFormData>(
    context: context,
    builder: (_) => ShopFormDialog(title: context.l10n.shopEditTitle, initial: shop),
  );
  if (data == null || !context.mounted) return;
  await runItemAction(
    context,
    () => controller.edit(
      ShopPatch(
        name: data.name,
        description: data.description ?? '',
        buybackPercent: data.buybackPercent,
      ),
    ),
    success: context.l10n.shopUpdated,
  );
}

Future<void> deleteShop(BuildContext context, ShopController controller, Shop shop) async {
  final l = context.l10n;
  final confirmed = await confirmAction(
    context,
    title: l.shopDeleteTitle,
    message: l.shopDeleteMessage(shop.name),
    confirmLabel: l.shopDeleteConfirm,
  );
  if (!confirmed || !context.mounted) return;
  final router = GoRouter.of(context);
  final done = await runItemAction(context, controller.delete, success: l.shopDeleted);
  if (done && router.canPop()) router.pop();
}

Future<void> editShopItem(
  BuildContext context,
  ShopController controller,
  String campaignId,
  ShopItem item,
) async {
  final patch = await showDialog<ShopItemPatch>(
    context: context,
    builder: (_) => ShopItemDialog(campaignId: campaignId, item: item),
  );
  if (patch == null || !context.mounted) return;
  await runItemAction(
    context,
    () => controller.updateItem(item.id, patch),
    success: context.l10n.itemsUpdated,
  );
}

Future<void> removeShopItem(BuildContext context, ShopController controller, ShopItem item) async {
  final l = context.l10n;
  final confirmed = await confirmAction(
    context,
    title: l.shopItemRemoveTitle,
    message: l.shopItemRemoveMessage(item.effective.name),
    confirmLabel: l.itemsRemove,
  );
  if (!confirmed || !context.mounted) return;
  await runItemAction(context, () => controller.removeItem(item.id), success: l.shopItemRemoved);
}
