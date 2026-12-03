import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_undo.dart';
import 'condition_picker.dart';

Future<void> addCombatState(BuildContext context, WidgetRef ref, CharacterDetail character) async {
  final picked = await showConditionPicker(
    context,
    taken: {for (final k in character.conditions) k.index},
    campaignId: character.campaignId,
  );
  if (picked == null || !context.mounted) return;
  if (picked.index == 'exhaustion') {
    await setCombatExhaustion(context, ref, character);
    return;
  }
  final l = context.l5e;
  final title = conditionTitle(l, picked.index, picked.displayName);
  await runUndoableCombat(
    context,
    ref,
    characterId: character.id,
    action: () => combatController(ref, character).patchCombat(
      CombatPatch(
        conditions: [
          ...character.conditions,
          CharacterCondition(index: picked.index),
        ],
      ),
    ),
    describe: (_, _) => l.vitalsConditionAdded(title),
  );
}

Future<void> setCombatExhaustion(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
) async {
  final l = context.l5e;
  final level = await showDialog<int>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(l.vitalsExhaustionTitle),
      children: [
        for (var level = 1; level <= 6; level++)
          SimpleDialogOption(
            key: Key('exhaustion-level-$level'),
            onPressed: () => Navigator.of(dialogContext).pop(level),
            child: Text(
              level == character.exhaustionLevel
                  ? l.vitalsExhaustionCurrent(level)
                  : l.vitalsExhaustionOption(level),
            ),
          ),
      ],
    ),
  );
  if (level == null || !context.mounted) return;
  await runUndoableCombat(
    context,
    ref,
    characterId: character.id,
    action: () => combatController(ref, character).patchCombat(CombatPatch(exhaustionLevel: level)),
    describe: (_, _) => l.vitalsExhaustionSet(conditionTitle(l, 'exhaustion'), level),
  );
}
