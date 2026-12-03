import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';

String? validateOptionalInt(Dnd5eLocalizations l, String? value, {int min = 0}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final parsed = int.tryParse(text);
  return parsed == null || parsed < min ? l.itemFormInvalidNumber : null;
}

String? validateOptionalDecimal(Dnd5eLocalizations l, String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final parsed = double.tryParse(text.replaceAll(',', '.'));
  return parsed == null || parsed < 0 ? l.itemFormInvalidNumber : null;
}

class ItemFormTextField extends StatelessWidget {
  const ItemFormTextField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.hint,
  });

  final String fieldKey;
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLines;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: Key(fieldKey),
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: maxLines == 1 ? 1 : 2,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    ),
  );
}

class ItemFormNumberField extends StatelessWidget {
  const ItemFormNumberField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
  });

  final String fieldKey;
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: Key(fieldKey),
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(),
          validator: (value) => validateOptionalInt(l, value),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
      ),
    );
  }
}
