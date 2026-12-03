import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';

Future<int?> promptNumber(
  BuildContext context, {
  required String title,
  required String label,
  int initial = 0,
  int min = 0,
  int? max,
  String? confirmLabel,
}) {
  final controller = TextEditingController(text: '$initial');
  return showDialog<int>(
    context: context,
    builder: (dialogContext) {
      String? error;
      final l = dialogContext.l5e;
      return StatefulBuilder(
        builder: (context, setState) {
          void submit() {
            final value = int.tryParse(controller.text.trim());
            if (value == null || value < min || (max != null && value > max)) {
              setState(
                () => error = max == null
                    ? l.numberPromptMinOnly(min)
                    : l.numberPromptRange(min, max),
              );
              return;
            }
            Navigator.of(dialogContext).pop(value);
          }

          return AlertDialog(
            title: Text(title),
            content: TextField(
              key: const Key('number-field'),
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: label, errorText: error),
              onSubmitted: (_) => submit(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.numberPromptCancel),
              ),
              FilledButton(
                key: const Key('number-confirm'),
                onPressed: submit,
                child: Text(confirmLabel ?? l.numberPromptConfirm),
              ),
            ],
          );
        },
      );
    },
  );
}
