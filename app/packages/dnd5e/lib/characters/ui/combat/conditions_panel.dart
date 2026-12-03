import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../catalog/ui/catalog_detail_links.dart' show openSpellDetail;
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/rule_icon_widgets.dart';
import '../../domain/character_format.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_state_actions.dart';
import 'combat_states.dart';
import 'combat_undo.dart';

class ConditionsPanel extends ConsumerWidget {
  const ConditionsPanel({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  Future<void> _remove(BuildContext context, WidgetRef ref, String index, String title) {
    final l = context.l5e;
    return runUndoableCombat(
      context,
      ref,
      characterId: character.id,
      action: () => combatController(ref, character).patchCombat(
        CombatPatch(
          conditions: [
            for (final other in character.conditions)
              if (other.index != index) other,
          ],
        ),
      ),
      describe: (_, _) => l.vitalsConditionRemoved(title),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final l = context.l5e;
    final states = combatStatesOf(l, ref, c);
    final concentrating = states.spellIndex;

    return Wrap(
      key: const Key('conditions-card'),
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (states.concentration case final concentration?)
          InputChip(
            key: const Key('concentration-chip'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            avatar: const AppIcon(AppIcons.anchor, size: 16),
            label: Text(concentration, overflow: TextOverflow.ellipsis),
            onPressed: concentrating == null ? null : () => openSpellDetail(context, concentrating),
            deleteButtonTooltipMessage: l.vitalsRemove,
            deleteIcon: const Icon(Icons.close, key: Key('concentration-lose')),
            onDeleted: !canEdit
                ? null
                : concentrating != null
                ? () => runUndoableCombat(
                    context,
                    ref,
                    characterId: c.id,
                    action: () => combatController(ref, c).setConcentration(null),
                    describe: (_, _) => l.vitalsConcentrationLost,
                  )
                : () => _remove(context, ref, concentrationConditionIndex, concentration),
          ),
        for (final (index, title) in states.conditions)
          InputChip(
            key: Key('condition-$index'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            avatar: conditionGlyph(index),
            label: Text(title),
            deleteButtonTooltipMessage: l.vitalsRemove,
            onDeleted: canEdit ? () => _remove(context, ref, index, title) : null,
          ),
        if (states.exhaustion case final exhaustion?)
          InputChip(
            key: const Key('condition-exhaustion'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            avatar: conditionGlyph('exhaustion'),
            label: Text(exhaustion),
            deleteButtonTooltipMessage: l.vitalsRemove,
            onPressed: canEdit ? () => setCombatExhaustion(context, ref, c) : null,
            onDeleted: canEdit
                ? () => runUndoableCombat(
                    context,
                    ref,
                    characterId: c.id,
                    action: () =>
                        combatController(ref, c).patchCombat(const CombatPatch(exhaustionLevel: 0)),
                    describe: (_, _) => l.vitalsConditionRemoved(conditionTitle(l, 'exhaustion')),
                  )
                : null,
          ),
        ActionChip(
          key: const Key('condition-add'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          avatar: const Icon(Icons.add, size: 16),
          label: Text(states.isEmpty ? l.vitalsCondition : l.vitalsAdd),
          tooltip: l.vitalsAddCondition,
          onPressed: canEdit ? () => addCombatState(context, ref, c) : null,
        ),
      ],
    );
  }
}
