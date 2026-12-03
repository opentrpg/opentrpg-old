import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

class ChangeRequestCommentDialog extends StatefulWidget {
  const ChangeRequestCommentDialog({
    super.key,
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.required,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final bool required;

  @override
  State<ChangeRequestCommentDialog> createState() => ChangeRequestCommentDialogState();
}

class ChangeRequestCommentDialogState extends State<ChangeRequestCommentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop<String>(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('comment-field'),
          controller: _controller,
          maxLength: 500,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: widget.label),
          validator: (value) => widget.required && (value == null || value.trim().isEmpty)
              ? context.l10n.changeRequestsCommentRequired
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.changeRequestsBack),
        ),
        FilledButton(
          key: const Key('comment-submit'),
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
