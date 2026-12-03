import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'hit_dice_picker.dart';

class RestRequestSheet extends StatefulWidget {
  const RestRequestSheet({super.key, required this.character});

  final CharacterDetail character;

  @override
  State<RestRequestSheet> createState() => _RestRequestSheetState();
}

class _RestRequestSheetState extends State<RestRequestSheet> {
  final Map<String, int> _spent = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final healing = expectedShortRestHealing(widget.character, _spent);
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('rest-request-sheet'),
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.restRequestShort, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.restRequestSheetPrompt),
            const SizedBox(height: 8),
            HitDicePicker(
              character: widget.character,
              spent: _spent,
              onChanged: (classIndex, count) => setState(() => _spent[classIndex] = count),
            ),
            const SizedBox(height: 8),
            Text(
              healing == null ? l.restRequestNoHitDice : l.restRequestHealing(healing),
              key: const Key('rest-request-healing'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(l.restRequestAfterApproval, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.restCancel)),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('rest-request-short-confirm'),
                  onPressed: () => Navigator.of(context).pop({
                    for (final e in _spent.entries)
                      if (e.value > 0) e.key: e.value,
                  }),
                  child: Text(l.restRequestSheetConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
