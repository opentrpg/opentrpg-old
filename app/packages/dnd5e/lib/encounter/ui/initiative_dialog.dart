import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';

Future<({int? value})?> editInitiative(
  BuildContext context, {
  required String name,
  required int? current,
  required int bonus,
}) => showDialog<({int? value})>(
  context: context,
  builder: (_) => _InitiativeDialog(name: name, current: current, bonus: bonus),
);

class _InitiativeDialog extends StatefulWidget {
  const _InitiativeDialog({required this.name, required this.current, required this.bonus});

  final String name;
  final int? current;
  final int bonus;

  @override
  State<_InitiativeDialog> createState() => _InitiativeDialogState();
}

class _InitiativeDialogState extends State<_InitiativeDialog> {
  late final _field = TextEditingController(text: widget.current?.toString() ?? '');

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_field.text.trim().replaceAll('−', '-'));
    if (value == null || value < -20 || value > 99) return;
    Navigator.pop(context, (value: value));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final bonus = widget.bonus >= 0 ? '+${widget.bonus}' : '−${-widget.bonus}';
    return AlertDialog(
      title: Text(l.initiativeTitle(widget.name)),
      content: TextField(
        key: const Key('initiative-field'),
        controller: _field,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[-−0-9]')),
          LengthLimitingTextInputFormatter(3),
        ],
        decoration: InputDecoration(helperText: l.initiativeBonus(bonus)),
        style: AppTypography.numeric,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            key: const Key('initiative-clear'),
            onPressed: () => Navigator.pop(context, (value: null)),
            child: Text(l.initiativeClear),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.initiativeCancel)),
        FilledButton(
          key: const Key('initiative-save'),
          onPressed: _save,
          child: Text(l.initiativeSave),
        ),
      ],
    );
  }
}
