import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';

class CompanionNameDialog extends StatefulWidget {
  const CompanionNameDialog({super.key, required this.initial, this.beastName});

  final String initial;
  final String? beastName;

  @override
  State<CompanionNameDialog> createState() => _CompanionNameDialogState();
}

class _CompanionNameDialogState extends State<CompanionNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(
        widget.beastName == null ? l.companionNameTitle : l.companionNameTitleOf(widget.beastName!),
      ),
      content: TextField(
        key: const Key('companion-name'),
        controller: _name,
        autofocus: true,
        maxLength: 100,
        decoration: InputDecoration(labelText: l.companionNameLabel),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.companionCancel)),
        FilledButton(
          key: const Key('companion-name-save'),
          onPressed: _submit,
          child: Text(l.companionSave),
        ),
      ],
    );
  }
}
