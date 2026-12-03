import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class LibraryFormData {
  const LibraryFormData({required this.title, this.description, required this.category});

  final String title;
  final String? description;
  final LibraryCategory category;
}

class LibraryFormDialog extends StatefulWidget {
  const LibraryFormDialog({super.key, this.initialTitle = ''});

  final String initialTitle;

  @override
  State<LibraryFormDialog> createState() => _LibraryFormDialogState();
}

class _LibraryFormDialogState extends State<LibraryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.initialTitle);
  final _description = TextEditingController();
  LibraryCategory _category = LibraryCategory.other;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _description.text.trim();
    Navigator.of(context).pop(
      LibraryFormData(
        title: _title.text.trim(),
        description: description.isEmpty ? null : description,
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.libraryFormTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('library-field-title'),
                controller: _title,
                autofocus: true,
                maxLength: 200,
                decoration: InputDecoration(labelText: context.l10n.libraryFormTitleField),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? context.l10n.libraryFormTitleRequired : null,
              ),
              TextFormField(
                key: const Key('library-field-description'),
                controller: _description,
                maxLength: 2000,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(labelText: context.l10n.libraryFormDescription),
              ),
              DropdownButtonFormField<LibraryCategory>(
                style: controlTextStyle(context),
                key: const Key('library-field-category'),
                initialValue: _category,
                decoration: InputDecoration(labelText: context.l10n.libraryFormCategory),
                items: [
                  for (final c in LibraryCategory.values)
                    DropdownMenuItem(value: c, child: Text(c.labelIn(context.l10n))),
                ],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.libraryCancel),
        ),
        FilledButton(
          key: const Key('library-form-submit'),
          onPressed: _submit,
          child: Text(context.l10n.libraryFormSubmit),
        ),
      ],
    );
  }
}
