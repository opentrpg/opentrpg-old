import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

class EditNameDialog extends StatefulWidget {
  const EditNameDialog({super.key, required this.initialName});

  final String initialName;

  @override
  State<EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.editNameTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('edit-name-field'),
          controller: _name,
          autofocus: true,
          maxLength: 100,
          decoration: InputDecoration(labelText: l.editNameLabel),
          validator: (v) => (v ?? '').trim().isEmpty ? l.editNameRequired : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.editNameCancel)),
        FilledButton(
          key: const Key('edit-name-save'),
          onPressed: _submit,
          child: Text(l.editNameSave),
        ),
      ],
    );
  }
}
