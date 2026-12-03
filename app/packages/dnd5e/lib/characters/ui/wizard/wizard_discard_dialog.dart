import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';

Future<bool> confirmWizardDiscard(BuildContext context) async {
  final l = context.l5e;
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.wizardDiscardTitle),
      content: Text(l.wizardDiscardBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.wizardDiscardKeep),
        ),
        FilledButton(
          key: const Key('wizard-discard'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.wizardDiscardConfirm),
        ),
      ],
    ),
  );
  return discard ?? false;
}
