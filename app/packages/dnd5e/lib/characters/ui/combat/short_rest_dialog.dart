import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'hit_dice_picker.dart';

class ShortRestDialog extends StatefulWidget {
  const ShortRestDialog({super.key, required this.character});

  final CharacterDetail character;

  @override
  State<ShortRestDialog> createState() => _ShortRestDialogState();
}

class _ShortRestDialogState extends State<ShortRestDialog> {
  final Map<String, int> _spent = {};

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
              onChanged: (classIndex, count) => setState(() => _spent[classIndex] = count),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.restCancel)),
        FilledButton(
          key: const Key('rest-short-confirm'),
          onPressed: () => Navigator.of(context).pop({
            for (final e in _spent.entries)
              if (e.value > 0) e.key: e.value,
          }),
          child: Text(l.restConfirm),
        ),
      ],
    );
  }
}
