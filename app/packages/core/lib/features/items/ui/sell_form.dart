import '../../../core/systems/game_system_ui.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../domain/items_format.dart';
import '../../../l10n/core_l10n.dart';

class SellForm extends ConsumerWidget {
  const SellForm({
    super.key,
    required this.campaignId,
    required this.item,
    required this.shops,
    required this.selected,
    required this.quantity,
    required this.onShop,
    required this.onQuantity,
  });

  final String campaignId;
  final CharacterItem item;
  final List<ShopSummary> shops;
  final ShopSummary selected;
  final int quantity;
  final ValueChanged<String> onShop;
  final ValueChanged<int> onQuantity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final system = ref.watch(campaignSystemUiProvider(campaignId));
    final templateId = item.templateId;
    final template = templateId == null ? null : ref.watch(system.itemTemplate(templateId)).value;
    final shop = ref.watch(shopControllerProvider(selected.id)).value;
    final shopPrice = shop?.items.where((s) => s.templateId == templateId && templateId != null);
    final unit = sellUnitCp(
      effectiveCostCp: item.effective.costCp,
      templateCostCp: template?.costCp,
      shopPriceCp: shopPrice == null || shopPrice.isEmpty ? null : shopPrice.first.priceCp,
    );
    final l = context.l10n;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          style: controlTextStyle(context),
          key: const Key('sell-shop'),
          initialValue: selected.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.sellShop, border: const OutlineInputBorder()),
          items: [
            for (final s in shops)
              DropdownMenuItem(
                value: s.id,
                child: Text(s.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) {
            if (id != null) onShop(id);
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(l.itemsQuantity),
            const Spacer(),
            IconButton(
              key: const Key('sell-minus'),
              onPressed: quantity > 1 ? () => onQuantity(quantity - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$quantity', key: const Key('sell-quantity')),
            IconButton(
              key: const Key('sell-plus'),
              onPressed: quantity < item.quantity ? () => onQuantity(quantity + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (item.attuned)
          Text(
            system.bindingLabel(BindingText.cannotSell),
            key: const Key('sell-attuned'),
            style: TextStyle(color: theme.colorScheme.error),
          )
        else if (unit == null)
          Text(l.sellNoPayout, key: const Key('sell-payout'))
        else
          Text(
            l.sellPayout(
              system.formatPrice(
                sellPayoutCp(
                  unitCp: unit,
                  quantity: quantity,
                  buybackPercent: selected.buybackPercent,
                ),
              ),
              selected.buybackPercent,
              system.formatPrice(unit * quantity),
            ),
            key: const Key('sell-payout'),
            style: theme.textTheme.titleSmall,
          ),
      ],
    );
  }
}
