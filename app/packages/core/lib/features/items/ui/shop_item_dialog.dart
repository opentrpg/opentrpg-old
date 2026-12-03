import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../data/models.dart';
import '../../../l10n/core_l10n.dart';

class ShopItemDialog extends ConsumerStatefulWidget {
  const ShopItemDialog({super.key, required this.campaignId, required this.item});

  final String campaignId;
  final ShopItem item;

  @override
  ConsumerState<ShopItemDialog> createState() => _ShopItemDialogState();
}

class _ShopItemDialogState extends ConsumerState<ShopItemDialog> {
  final _formKey = GlobalKey<FormState>();

  GameSystemUi get _system => ref.read(campaignSystemUiProvider(widget.campaignId));

  late final TextEditingController _price = TextEditingController(
    text: _system.moneyInputText(widget.item.priceCp),
  );
  late final TextEditingController _stock = TextEditingController(
    text: widget.item.stock?.toString() ?? '',
  );

  @override
  void dispose() {
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final stock = _stock.text.trim();
    Navigator.of(context).pop(
      ShopItemPatch(
        priceCp: _system.parseMoney(_price.text),
        stock: stock.isEmpty ? null : int.parse(stock),
        unlimitedStock: stock.isEmpty,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.shopItemEditTitle(widget.item.effective.name)),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('shop-item-price'),
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => _system.parseMoney(v ?? '') == null ? l.itemsPriceInvalid : null,
              decoration: InputDecoration(
                labelText: l.itemsPriceLabel(_system.moneyInputUnit),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('shop-item-stock'),
              controller: _stock,
              keyboardType: TextInputType.number,
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return null;
                final n = int.tryParse(text);
                return n == null || n < 0 ? l.itemsStockInvalid : null;
              },
              decoration: InputDecoration(
                labelText: l.itemsStock,
                helperText: l.itemsStockHelper,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('shop-item-save'),
          onPressed: _submit,
          child: Text(l.itemsSave),
        ),
      ],
    );
  }
}
