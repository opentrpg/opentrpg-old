import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show CharacterDetail;
import '../../../core/network/api_error.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/app_message.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../../../l10n/core_l10n.dart';
import 'item_feedback.dart';
import 'sell_form.dart';

class SellDialog extends ConsumerStatefulWidget {
  const SellDialog({super.key, required this.character, required this.item});

  final CharacterDetail character;
  final CharacterItem item;

  @override
  ConsumerState<SellDialog> createState() => _SellDialogState();
}

class _SellDialogState extends ConsumerState<SellDialog> {
  String? _shopId;
  int _quantity = 1;
  bool _busy = false;

  Future<void> _sell(ShopSummary shop) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    TradeResult? result;
    setState(() => _busy = true);
    final done = await runItemAction(context, () async {
      result = await ref
          .read(shopControllerProvider(shop.id).notifier)
          .sell(characterId: widget.character.id, itemId: widget.item.id, quantity: _quantity);
    }, errors: {400: l.sellCannotSell, 409: l.shopClosedNotice});
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    final total = result?.transaction.total;
    final system = ref.read(campaignSystemUiProvider(widget.character.campaignId));
    showAppMessageWith(
      messenger,
      total == null ? l.sellDone : l.sellDoneWithTotal(system.formatPrice(total)),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    final shops = ref.watch(shopsControllerProvider(widget.character.campaignId));

    Widget body;
    ShopSummary? selected;
    if (shops.isLoading && !shops.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else if (shops.hasError && !shops.hasValue) {
      body = Text(describeItemError(shops.error!));
    } else {
      final open = [
        for (final s in shops.requireValue)
          if (s.isOpen) s,
      ];
      if (open.isEmpty) {
        body = Text(l.sellNoShops, key: const Key('sell-no-shops'));
      } else {
        selected = open.firstWhere((s) => s.id == _shopId, orElse: () => open.first);
        body = SellForm(
          campaignId: widget.character.campaignId,
          item: item,
          shops: open,
          selected: selected,
          quantity: _quantity,
          onShop: (id) => setState(() => _shopId = id),
          onQuantity: (q) => setState(() => _quantity = q),
        );
      }
    }

    final system = ref.watch(campaignSystemUiProvider(widget.character.campaignId));
    final canSell = selected != null && !system.isBound(item) && !_busy;
    return AlertDialog(
      title: Text(l.sellTitle(item.effective.name)),
      content: SingleChildScrollView(child: body),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('sell-confirm'),
          onPressed: canSell ? () => _sell(selected!) : null,
          child: Text(l.sellConfirm),
        ),
      ],
    );
  }
}
