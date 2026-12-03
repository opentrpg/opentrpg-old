import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import 'composed_item.dart';

class ComposerExtrasForm extends StatelessWidget {
  const ComposerExtrasForm({
    super.key,
    required this.formKey,
    required this.mode,
    required this.system,
    required this.quantity,
    required this.price,
    required this.stock,
  });

  final GlobalKey<FormState> formKey;
  final ComposerMode mode;
  final GameSystemUi system;
  final TextEditingController quantity;
  final TextEditingController price;
  final TextEditingController stock;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? positiveInt(String? value) {
      final parsed = int.tryParse(value?.trim() ?? '');
      return parsed == null || parsed < 1 ? l.composerQuantityInvalid : null;
    }

    return Form(
      key: formKey,
      child: mode == ComposerMode.inventory
          ? TextFormField(
              key: const Key('composer-quantity'),
              controller: quantity,
              keyboardType: TextInputType.number,
              validator: positiveInt,
              decoration: InputDecoration(labelText: l.itemsQuantity, border: OutlineInputBorder()),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('composer-price'),
                    controller: price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) =>
                        system.parseMoney(v ?? '') == null ? l.itemsPriceInvalid : null,
                    decoration: InputDecoration(
                      labelText: l.itemsPriceLabel(system.moneyInputUnit),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: const Key('composer-stock'),
                    controller: stock,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final parsed = int.tryParse(text);
                      return parsed == null || parsed < 0 ? l.itemsStockInvalid : null;
                    },
                    decoration: InputDecoration(
                      labelText: l.itemsStock,
                      helperText: l.itemsStockHelper,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
