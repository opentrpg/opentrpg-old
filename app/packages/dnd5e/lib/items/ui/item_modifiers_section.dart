import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'item_form_model.dart';
import 'item_modifier_editor.dart';

const maxItemModifiers = 10;

class ItemModifiersSection extends StatelessWidget {
  const ItemModifiersSection({super.key, required this.model, required this.onChanged});

  final ItemFormModel model;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.itemFormModifiers, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(l.itemFormModifiersHelp, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (var i = 0; i < model.modifiers.length; i++)
          ItemModifierCard(
            key: ObjectKey(model.modifiers[i]),
            index: i,
            row: model.modifiers[i],
            onChanged: onChanged,
            onRemove: () {
              model.removeModifier(i);
              onChanged();
            },
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('modifier-add'),
            onPressed: model.modifiers.length >= maxItemModifiers
                ? null
                : () {
                    model.addModifier();
                    onChanged();
                  },
            icon: const Icon(Icons.add),
            label: Text(l.itemFormAddModifier),
          ),
        ),
      ],
    );
  }
}
