import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'hit_dice_picker.dart';
import 'rest_entity_repair.dart';

typedef ShortRestAnswer = ({Map<String, int> hitDice, Map<String, Object>? entityHitDice});

class ShortRestDialog extends StatefulWidget {
  const ShortRestDialog({super.key, required this.character});

  final CharacterDetail character;

  @override
  State<ShortRestDialog> createState() => _ShortRestDialogState();
}

class _ShortRestDialogState extends State<ShortRestDialog> {
  final Map<String, int> _spent = {};
  final Map<String, int> _entitySpent = {};

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(l.restShort),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.restDialogPrompt),
            const SizedBox(height: 8),
            HitDicePicker(
              character: widget.character,
              spent: _spent,
              reserved: _entitySpent,
              onChanged: (classIndex, count) => setState(() => _spent[classIndex] = count),
            ),
            if (hitDiceRepairTarget(widget.character) case final entity?)
              RestEntityRepair(
                character: widget.character,
                entity: entity,
                spent: _entitySpent,
                reserved: _spent,
                onChanged: (classIndex, count) => setState(() => _entitySpent[classIndex] = count),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.restCancel)),
        FilledButton(
          key: const Key('rest-short-confirm'),
          onPressed: () => Navigator.of(context).pop((
            hitDice: {
              for (final e in _spent.entries)
                if (e.value > 0) e.key: e.value,
            },
            entityHitDice: entityHitDicePayload(
              hitDiceRepairTarget(widget.character),
              _entitySpent,
            ),
          )),
          child: Text(l.restConfirm),
        ),
      ],
    );
  }
}
