import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../../../core/theme/row_icon.dart';

class ShopItemTile extends StatelessWidget {
  const ShopItemTile({
    super.key,
    required this.item,
    required this.system,
    required this.isDm,
    required this.canBuy,
    required this.shopOpen,
    required this.buyerName,
    required this.money,
    required this.missing,
    required this.onBuy,
    required this.onEdit,
    required this.onRemove,
    required this.onOpenDetail,
  });

  final ShopItem item;
  final GameSystemUi system;
  final bool isDm;
  final bool canBuy;
  final bool shopOpen;
  final String? buyerName;
  final int? money;
  final int? missing;
  final ValueChanged<ShopItem> onBuy;
  final ValueChanged<ShopItem> onEdit;
  final ValueChanged<ShopItem> onRemove;
  final ValueChanged<ShopItem> onOpenDetail;

  Widget _buyButton(BuildContext context, int? short) {
    final button = FilledButton.tonal(
      key: Key('shop-buy-${item.id}'),
      style: tonalButtonStyle(context),
      onPressed: item.soldOut || !shopOpen || short != null ? null : () => onBuy(item),
      child: Text(item.soldOut ? context.l10n.shopSoldOut : context.l10n.buyConfirm),
    );
    final have = money;
    if (short == null || have == null) return button;
    final l = context.l10n;
    final who = buyerName ?? l.shopYourCharacter;
    return Tooltip(
      key: Key('shop-buy-why-${item.id}'),
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      message: l.shopBuyWhy(
        who,
        system.formatMoney(have),
        system.formatPrice(item.price),
        system.formatShortfall(short, item.price),
      ),
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final short = item.soldOut ? null : missing;
    Widget faded(Widget child) => short == null ? child : Opacity(opacity: 0.6, child: child);
    return ListTile(
      key: Key('shop-item-${item.id}'),
      onTap: () => onOpenDetail(item),
      leading: faded(
        RowIcon(
          system.itemCategoryIcon(item.effective.category, subcategory: item.effective.subcategory),
        ),
      ),
      title: faded(
        Text(
          system.itemDisplayName(
            item.effective.name,
            index: item.effective.index,
            raw: item.effective.raw,
          ),
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          faded(
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: system.formatPrice(item.price), style: AppTypography.numeric),
                  TextSpan(
                    text:
                        ' · ${item.isUnlimited ? l.shopStockUnlimited : l.shopStockCount(item.stock!)}',
                  ),
                ],
              ),
              key: Key('shop-item-info-${item.id}'),
            ),
          ),
          if (short != null)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${l.shopItemMissing} '),
                  TextSpan(
                    text: system
                        .formatShortfall(short, item.price)
                        .replaceAllMapped(RegExp(r'(\d) '), (m) => '${m[1]} '),
                    style: AppTypography.numeric,
                  ),
                ],
              ),
              key: Key('shop-item-short-${item.id}'),
              style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.boneMuted),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canBuy) _buyButton(context, short),
          if (isDm)
            PopupMenuButton<String>(
              key: Key('shop-item-menu-${item.id}'),
              onSelected: (value) => value == 'edit' ? onEdit(item) : onRemove(item),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l.itemsEdit)),
                PopupMenuItem(value: 'remove', child: Text(l.itemsRemove)),
              ],
            ),
        ],
      ),
    );
  }
}
