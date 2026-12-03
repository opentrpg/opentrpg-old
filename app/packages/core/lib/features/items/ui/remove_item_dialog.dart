import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class RemoveItemDialog extends StatefulWidget {
  const RemoveItemDialog({super.key, required this.item});

  final CharacterItem item;

  @override
  State<RemoveItemDialog> createState() => RemoveItemDialogState();
}

class RemoveItemDialogState extends State<RemoveItemDialog> {
  late int _quantity = widget.item.quantity;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    return AlertDialog(
      title: Text(l.inventoryRemoveTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.inventoryRemoveMessage(item.effective.name)),
          if (item.quantity > 1) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text(l.itemsQuantity),
                const Spacer(),
                IconButton(
                  key: const Key('remove-minus'),
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_quantity', key: const Key('remove-quantity')),
                IconButton(
                  key: const Key('remove-plus'),
                  onPressed: _quantity < item.quantity ? () => setState(() => _quantity++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('confirm-action'),
          onPressed: () => Navigator.of(context).pop(_quantity),
          child: Text(l.itemsRemove),
        ),
      ],
    );
  }
}
