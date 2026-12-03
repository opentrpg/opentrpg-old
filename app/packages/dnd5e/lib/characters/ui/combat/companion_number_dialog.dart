import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';

class CompanionHitDiceDialog extends StatefulWidget {
  const CompanionHitDiceDialog({
    super.key,
    required this.dice,
    required this.min,
    required this.max,
  });

  final String dice;
  final int min;
  final int max;

  @override
  State<CompanionHitDiceDialog> createState() => _CompanionHitDiceDialogState();
}

class _CompanionHitDiceDialogState extends State<CompanionHitDiceDialog> {
  final _value = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_value.text.trim());
    if (value == null || value < widget.min || value > widget.max) {
      setState(() => _error = context.l5e.companionHitDiceInvalid(widget.min, widget.max));
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(l.companionHitDiceTitle(widget.dice)),
      content: TextField(
        key: const Key('companion-hit-dice-value'),
        controller: _value,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: l.companionHitDiceLabel(widget.min, widget.max),
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.companionCancel)),
        FilledButton(
          key: const Key('companion-hit-dice-save'),
          onPressed: _submit,
          child: Text(l.companionSave),
        ),
      ],
    );
  }
}
