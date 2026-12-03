import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

Future<int?> askJournalSession(BuildContext context) =>
    showDialog<int>(context: context, builder: (_) => const _JumpDialog());

class _JumpDialog extends StatefulWidget {
  const _JumpDialog();

  @override
  State<_JumpDialog> createState() => _JumpDialogState();
}

class _JumpDialogState extends State<_JumpDialog> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _go() => Navigator.pop(context, int.tryParse(_field.text));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.sessionsJournalJump),
      content: TextField(
        key: const Key('journal-jump-number'),
        controller: _field,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: l.sessionsJournalJumpNumber),
        onSubmitted: (_) => _go(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.sessionsJournalJumpCancel),
        ),
        FilledButton(
          key: const Key('journal-jump-go'),
          onPressed: _go,
          child: Text(l.sessionsJournalJumpGo),
        ),
      ],
    );
  }
}
