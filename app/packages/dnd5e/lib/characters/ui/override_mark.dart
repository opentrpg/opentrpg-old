import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class OverrideMark extends StatelessWidget {
  const OverrideMark({super.key, required this.character, required this.field});

  final CharacterDetail character;
  final String field;

  @override
  Widget build(BuildContext context) {
    final override = character.overrideOf(field);
    if (!character.sheet.isOverridden(field) && override == null) return const SizedBox.shrink();
    final note = override?.note;
    return Tooltip(
      message: (note == null || note.isEmpty) ? context.l5e.sheetOverrideTooltip : note,
      triggerMode: TooltipTriggerMode.longPress,
      showDuration: const Duration(seconds: 4),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          Icons.edit_note,
          key: Key('override-$field'),
          size: 18,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
