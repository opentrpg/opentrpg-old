import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

typedef ResourceSpendChoice = ({int amount, bool hit});

Future<ResourceSpendChoice?> showResourceSpendDialog(
  BuildContext context, {
  required CharacterResource resource,
  required int max,
}) {
  final controller = TextEditingController(text: '$max');
  final keep = resource.spend?.onMiss == ResourceOnMiss.keep;
  return showDialog<ResourceSpendChoice>(
    context: context,
    builder: (dialogContext) {
      String? error;
      final l = dialogContext.l5e;
      return StatefulBuilder(
        builder: (context, setState) {
          void submit(bool hit) {
            final value = int.tryParse(controller.text.trim());
            if (value == null || value < 1 || value > max) {
              setState(() => error = l.numberPromptRange(1, max));
              return;
            }
            Navigator.of(dialogContext).pop((amount: value, hit: hit));
          }

          return AlertDialog(
            key: Key('resource-${resource.id}-spend-dialog'),
            title: Text(l.resourcesSpendTitle(resource.name)),
            content: TextField(
              key: const Key('number-field'),
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.resourcesSpendAmount(max), errorText: error),
              onSubmitted: keep ? null : (_) => submit(true),
            ),
            actions: [
              TextButton(
                key: const Key('resource-spend-cancel'),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.resourcesSpendCancel),
              ),
              if (keep)
                TextButton(
                  key: const Key('resource-spend-miss'),
                  onPressed: () => submit(false),
                  child: Text(l.resourcesSpendMiss),
                ),
              FilledButton(
                key: const Key('resource-spend-confirm'),
                onPressed: () => submit(true),
                child: Text(keep ? l.resourcesSpendHit : l.resourcesSpend),
              ),
            ],
          );
        },
      );
    },
  );
}
