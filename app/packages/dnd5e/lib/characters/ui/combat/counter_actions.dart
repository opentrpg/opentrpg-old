import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_errors.dart';

extension CounterActionTimingLabel on CounterActionTiming {
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    CounterActionTiming.action => l.actionTypeAction,
    CounterActionTiming.bonusAction => l.actionTypeBonusAction,
    CounterActionTiming.reaction => l.actionTypeReaction,
    CounterActionTiming.free => l.counterActionFree,
  };
}

class CounterActionButtons extends ConsumerWidget {
  const CounterActionButtons({
    super.key,
    required this.character,
    required this.counter,
    required this.canEdit,
  });

  final CharacterDetail character;
  final CharacterCounter counter;
  final bool canEdit;

  Future<void> _run(BuildContext context, WidgetRef ref, CounterAction action) async {
    final l = context.l5e;
    final roll = action.needsRoll
        ? DiceExpression.tryParse(action.expr)?.roll(ref.read(diceRandomProvider))
        : null;
    CounterActionResult? result;
    final done = await runCombat(context, () async {
      result = await combatController(
        ref,
        character,
      ).runCounterAction(action.key, value: roll?.total);
    });
    if (roll != null) ref.read(diceControllerProvider.notifier).record(roll, label: action.name);
    final outcome = result;
    if (!done || outcome == null || !context.mounted) return;
    showCombatMessage(
      context,
      l.counterActionResult(action.name, outcome.value, counter.name, outcome.total),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final actions = character.combat.actionsOf(counter.key);
    if (actions.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final a in actions)
          Tooltip(
            message: [l.counterActionTooltip(a.expr, counter.name), ?a.originalName].join('\n'),
            child: FilledButton.tonal(
              key: Key('counter-action-${a.key}'),
              onPressed: canEdit && !a.exhausted ? () => _run(context, ref, a) : null,
              child: Text(
                [
                  a.name,
                  ?a.timing?.labelOf(l),
                  if (a.uses case final uses?) l.counterActionUses(uses.current, uses.max),
                ].join(' · '),
              ),
            ),
          ),
      ],
    );
  }
}
