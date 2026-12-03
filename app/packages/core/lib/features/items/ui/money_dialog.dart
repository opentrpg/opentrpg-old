import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/money_tap.dart';
import '../../../l10n/core_l10n.dart';

class MoneyDialog extends StatefulWidget {
  const MoneyDialog({super.key, required this.system, required this.money});

  final GameSystemUi system;

  final int money;

  @override
  State<MoneyDialog> createState() => MoneyDialogState();
}

class MoneyDialogState extends State<MoneyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _delta = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _delta.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      delta: widget.system.parseMoney(_delta.text, allowNegative: true)!,
      reason: _reason.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.inventoryMoneyEdit),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoneyTap(
              minorUnits: widget.money,
              system: widget.system,
              child: Text(l.inventoryMoneyCurrent(widget.system.formatMoney(widget.money))),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('money-delta'),
              controller: _delta,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validator: (v) {
                final cp = widget.system.parseMoney(v ?? '', allowNegative: true);
                return cp == null || cp == 0
                    ? l.inventoryMoneyAmountInvalid(widget.system.moneyInputUnit)
                    : null;
              },
              decoration: InputDecoration(
                labelText: l.inventoryMoneyAmountLabel(widget.system.moneyInputUnit),
                helperText: l.inventoryMoneyAmountHelper,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('money-reason'),
              controller: _reason,
              validator: (v) => (v ?? '').trim().isEmpty ? l.inventoryMoneyReasonRequired : null,
              decoration: InputDecoration(
                labelText: l.inventoryMoneyReason,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(key: const Key('money-submit'), onPressed: _submit, child: Text(l.itemsSave)),
      ],
    );
  }
}
