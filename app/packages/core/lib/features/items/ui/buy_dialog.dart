import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../../../l10n/core_l10n.dart';

typedef BuyChoice = ({String characterId, int quantity});

class BuyDialog extends ConsumerStatefulWidget {
  const BuyDialog({
    super.key,
    required this.item,
    required this.characters,
    this.initialCharacterId,
  });

  final ShopItem item;

  final List<CharacterSummary> characters;
  final String? initialCharacterId;

  @override
  ConsumerState<BuyDialog> createState() => _BuyDialogState();
}

class _BuyDialogState extends ConsumerState<BuyDialog> {
  late String _characterId = widget.characters.any((c) => c.id == widget.initialCharacterId)
      ? widget.initialCharacterId!
      : widget.characters.first.id;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    final theme = Theme.of(context);
    final money = ref.watch(inventoryControllerProvider(_characterId)).value?.copperPieces;
    final system = ref.watch(campaignSystemUiProvider(widget.characters.first.campaignId));
    final total = item.priceCp * _quantity;
    final maxQuantity = item.stock;
    return AlertDialog(
      title: Text(l.buyTitle(item.effective.name)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.characters.length == 1)
              Text(
                l.buyBy(widget.characters.single.name),
                key: const Key('buy-character-name'),
                style: theme.textTheme.bodyLarge,
              )
            else
              DropdownButtonFormField<String>(
                style: controlTextStyle(context),
                key: const Key('buy-character'),
                initialValue: _characterId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l.buyCharacter,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final c in widget.characters)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (id) => setState(() => _characterId = id ?? _characterId),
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
              Text(l.buyMoney(system.formatMoney(money)), key: const Key('buy-money')),
              if (money < total)
                Text(
                  l.buyInsufficient,
                  key: const Key('buy-insufficient'),
                  style: TextStyle(color: theme.colorScheme.error),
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
                        .pop<BuyChoice>((characterId: _characterId, quantity: _quantity)),
          child: Text(l.buyConfirm),
        ),
      ],
    );
  }
}
