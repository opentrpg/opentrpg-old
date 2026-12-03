import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/money_tap.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../../../l10n/core_l10n.dart';

typedef BuyChoice = ({String characterId, int quantity});

class BuyDialog extends ConsumerStatefulWidget {
  const BuyDialog({super.key, required this.item, required this.buyer});

  final ShopItem item;
  final CharacterSummary buyer;

  @override
  ConsumerState<BuyDialog> createState() => _BuyDialogState();
}

class _BuyDialogState extends ConsumerState<BuyDialog> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    final buyer = widget.buyer;
    final theme = Theme.of(context);
    final money = ref.watch(inventoryControllerProvider(buyer.id)).value?.money;
    final system = ref.watch(campaignSystemUiProvider(buyer.campaignId));
    final total = item.price * _quantity;
    final maxQuantity = item.stock;
    return AlertDialog(
      title: Text(
        l.buyTitle(
          system.itemDisplayName(
            item.effective.name,
            index: item.effective.index,
            raw: item.effective.raw,
          ),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.buyBy(buyer.name),
              key: const Key('buy-character-name'),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(l.itemsQuantity),
                const Spacer(),
                IconButton(
                  key: const Key('buy-minus'),
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_quantity', key: const Key('buy-quantity')),
                IconButton(
                  key: const Key('buy-plus'),
                  onPressed: maxQuantity == null || _quantity < maxQuantity
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.buyTotal(system.formatPrice(total)),
              key: const Key('buy-total'),
              style: theme.textTheme.titleSmall,
            ),
            if (money != null) ...[
              MoneyTap(
                minorUnits: money,
                system: system,
                child: Text(l.buyMoney(system.formatMoney(money)), key: const Key('buy-money')),
              ),
              if (money < total)
                Text(
                  l.buyInsufficient,
                  key: const Key('buy-insufficient'),
                  style: TextStyle(color: theme.colorScheme.error),
                )
              else
                Text(
                  l.buyLeftAfter(system.formatMoney(money - total)),
                  key: const Key('buy-left-after'),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('buy-confirm'),
          onPressed: money != null && money < total
              ? null
              : () =>
                    Navigator.of(context)
                        .pop<BuyChoice>((characterId: buyer.id, quantity: _quantity)),
          child: Text(l.buyConfirm),
        ),
      ],
    );
  }
}
