import 'package:flutter/material.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../number_prompt.dart';
import '../panels/arcane_recovery_dialog.dart';
import 'panel_context.dart';
import 'panel_effects.dart';
import 'panel_rows.dart';
import 'slot_dice_dialog.dart';

typedef PanelChoice = ({Map<String, Object?> params, ({String expression, String label})? roll});

Future<bool> runChoiceAction(
  BuildContext context,
  ActionRow row,
  PanelContext panel, {
  VoidCallback? onDone,
}) async {
  final params = <String, Object?>{};
  ({String expression, String label})? roll;
  for (final effect in row.effects.where((e) => e.needsChoice)) {
    final choice = await _choose(context, row, effect, panel);
    if (choice == null || !context.mounted) return false;
    params.addAll(choice.params);
    roll = choice.roll ?? roll;
  }
  final done = await panel.run(row, params);
  if (done) onDone?.call();
  if (done && roll != null && context.mounted) {
    await rollAndShow(context, roll.expression, label: roll.label);
  }
  return done;
}

Future<PanelChoice?> _choose(
  BuildContext context,
  ActionRow row,
  PanelEffect effect,
  PanelContext panel,
) => switch (effect.kind) {
  PanelEffectKind.spendSlotForDice => _chooseSlotDice(context, row, effect, panel),
  PanelEffectKind.recoverSlots => _chooseRecovery(context, row, effect, panel),
  _ => _chooseAmount(context, row, effect),
};

Future<PanelChoice?> _chooseSlotDice(
  BuildContext context,
  ActionRow row,
  PanelEffect effect,
  PanelContext panel,
) async {
  final chosen = await showDialog<SlotDiceChoice>(
    context: context,
    builder: (_) => SlotDiceDialog(
      rowId: row.id,
      title: panel.titleOf(row),
      effect: effect,
      slots: panel.slots,
    ),
  );
  if (chosen == null || !context.mounted) return null;
  final label = panel.titleOf(row);
  return (
    params: {'slotLevel': chosen.level},
    roll: (
      expression: chosen.damage,
      label: chosen.critical ? context.l5e.criticalDamageRollCriticalLabel(label) : label,
    ),
  );
}

Future<PanelChoice?> _chooseRecovery(
  BuildContext context,
  ActionRow row,
  PanelEffect effect,
  PanelContext panel,
) async {
  final levels = await showDialog<List<int>>(
    context: context,
    builder: (_) => ArcaneRecoveryDialog(
      slots: panel.slots,
      budget: effect.budget ?? 0,
      maxLevel: effect.maxSlotLevel ?? 9,
      title: panel.titleOf(row),
    ),
  );
  if (levels == null || levels.isEmpty) return null;
  return (params: {'slotLevels': levels}, roll: null);
}

Future<PanelChoice?> _chooseAmount(BuildContext context, ActionRow row, PanelEffect effect) async {
  final amount = await promptNumber(
    context,
    title: row.label,
    label: context.l5e.panelAmountLabel,
    initial: 1,
    min: 1,
  );
  return amount == null ? null : (params: {'amount': amount}, roll: null);
}
