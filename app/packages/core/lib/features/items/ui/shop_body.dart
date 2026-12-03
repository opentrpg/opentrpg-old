import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart'
    show CharacterStatus, CharacterSummary;
import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/money_tap.dart';
import '../../../l10n/core_l10n.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import 'buyer_picker.dart';
import 'shop_item_tile.dart';
import 'shop_items_section.dart';

class ShopBody extends ConsumerWidget {
  const ShopBody({
    super.key,
    required this.system,
    required this.shop,
    required this.isDm,
    required this.mine,
    required this.characterId,
    required this.onBuyer,
    required this.onBuy,
    required this.onSetOpen,
    required this.onEditItem,
    required this.onRemoveItem,
    required this.onOpenDetail,
  });

  final GameSystemUi system;
  final Shop shop;
  final bool isDm;
  final List<CharacterSummary> mine;
  final String? characterId;
  final ValueChanged<String> onBuyer;
  final ValueChanged<ShopItem> onBuy;
  final ValueChanged<bool> onSetOpen;
  final ValueChanged<ShopItem> onEditItem;
  final ValueChanged<ShopItem> onRemoveItem;
  final ValueChanged<ShopItem> onOpenDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final buyer = buyerOf(mine, characterId);
    final money = buyer == null
        ? null
        : ref.watch(inventoryControllerProvider(buyer.id)).value?.money;
    final description = shop.description;

    final list = ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (description != null && description.isNotEmpty)
                Text(description),
              const SizedBox(height: 4),
              Text(
                l.shopsBuyback(shop.buybackPercent),
                key: const Key('shop-buyback-label'),
                style: theme.textTheme.bodySmall,
              ),
              if (!shop.isOpen)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Chip(
                    key: const Key('shop-closed-chip'),
                    label: Text(l.shopsClosed),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
        ),
        if (isDm)
          SwitchListTile(
            key: const Key('shop-open-switch'),
            title: Text(l.shopOpenSwitch),
            value: shop.isOpen,
            onChanged: onSetOpen,
          ),
        if (shop.items.isEmpty)
          EmptyState(
            key: const Key('shop-empty'),
            icon: AppIcons.treasure,
            title: l.shopEmptyTitle,
            message: isDm
                ? l.shopEmptyDm
                : l.shopEmptyPlayer(system.gameMasterTerm(context).short),
          ),
        if (shop.items.isNotEmpty)
          ShopItemsSection(
            items: shop.items,
            system: system,
            money: isDm ? null : money,
            tileOf: (item) => ShopItemTile(
              item: item,
              system: system,
              isDm: isDm,
              canBuy: !isDm || mine.isNotEmpty,
              shopOpen: shop.isOpen,
              buyerName: buyer?.name,
              money: money,
              missing: money == null || item.price <= money
                  ? null
                  : item.price - money,
              onBuy: onBuy,
              onEdit: onEditItem,
              onRemove: onRemoveItem,
              onOpenDetail: onOpenDetail,
            ),
          ),
      ],
    );

    if (buyer == null) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          key: const Key('shop-money-header'),
          decoration: BoxDecoration(
            color: tokens.stone,
            border: Border(
              bottom: BorderSide(color: tokens.rune.withValues(alpha: 0.8)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BuyerPicker(system: system, mine: mine, buyer: buyer, onChanged: onBuyer),
                MoneyTap(
                  minorUnits: money ?? 0,
                  system: system,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${l.shopMoneyYouHave} '),
                        TextSpan(
                          text: money == null ? '…' : system.formatMoney(money),
                          style: AppTypography.numeric,
                        ),
                      ],
                    ),
                    key: const Key('shop-money'),
                    style: theme.textTheme.bodyLarge?.copyWith(color: tokens.bone),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: list),
      ],
    );
  }
}

CharacterSummary? buyerOf(List<CharacterSummary> mine, String? characterId) =>
    mine.where((c) => c.id == characterId).firstOrNull ??
    mine.where((c) => c.status == CharacterStatus.active).firstOrNull ??
    mine.firstOrNull;
