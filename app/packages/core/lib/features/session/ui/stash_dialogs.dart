import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class StashMoneyDialog extends StatefulWidget {
  const StashMoneyDialog({super.key, required this.system});

  final GameSystemUi system;

  @override
  State<StashMoneyDialog> createState() => _StashMoneyDialogState();
}

class _StashMoneyDialogState extends State<StashMoneyDialog> {
  final _amount = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final cp = widget.system.parseMoney(_amount.text, allowNegative: true);
    if (cp == null || cp == 0) {
      setState(() => _error = context.l10n.sessionStashGoldInvalid(widget.system.moneyInputUnit));
      return;
    }
    Navigator.of(context).pop(cp);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final currency = widget.system.currencyTerm(context);
    return AlertDialog(
      title: Text(strings.sessionStashMoneyTitle(currency.noun, currency.capitalized)),
      content: TextField(
        key: const Key('stash-gold-amount'),
        controller: _amount,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: strings.sessionStashGoldAmount(widget.system.moneyInputUnit),
          helperText: strings.sessionStashGoldNegative,
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.sessionCancel),
        ),
        FilledButton(
          key: const Key('stash-gold-confirm'),
          onPressed: _submit,
          child: Text(strings.sessionSave),
        ),
      ],
    );
  }
}

class EditStashItemDialog extends StatefulWidget {
  const EditStashItemDialog({super.key, required this.item});

  final StashItem item;

  @override
  State<EditStashItemDialog> createState() => _EditStashItemDialogState();
}

class _EditStashItemDialogState extends State<EditStashItemDialog> {
  late final _quantity = TextEditingController(text: '${widget.item.quantity}');
  late final _notes = TextEditingController(text: widget.item.notes ?? '');
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final quantity = int.tryParse(_quantity.text.trim());
    if (quantity == null || quantity < 1) {
      setState(() => _error = context.l10n.sessionStashQuantityInvalid);
      return;
    }
    Navigator.of(context).pop((quantity: quantity, notes: _notes.text));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return AlertDialog(
      title: Text(widget.item.item.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('stash-edit-quantity'),
            controller: _quantity,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: strings.sessionStashQuantity,
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('stash-edit-notes'),
            controller: _notes,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: strings.sessionStashNotes,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.sessionCancel),
        ),
        FilledButton(
          key: const Key('stash-edit-save'),
          onPressed: _submit,
          child: Text(strings.sessionSave),
        ),
      ],
    );
  }
}
