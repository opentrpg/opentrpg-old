import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

class ItemNotesDialog extends StatefulWidget {
  const ItemNotesDialog({super.key, required this.initial});

  final String initial;

  @override
  State<ItemNotesDialog> createState() => ItemNotesDialogState();
}

class ItemNotesDialogState extends State<ItemNotesDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.inventoryNotesTitle),
      content: TextField(
        key: const Key('item-notes'),
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('item-notes-save'),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l.itemsSave),
        ),
      ],
    );
  }
}
