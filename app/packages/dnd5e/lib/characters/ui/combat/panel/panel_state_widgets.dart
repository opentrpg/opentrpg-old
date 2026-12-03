import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../domain/character_format.dart';
import 'critical_damage_roll.dart';
import 'panel_context.dart';
import 'panel_effects.dart';
import 'panel_frame.dart';
import 'panel_row_widgets.dart';
import 'panel_rows.dart';
import 'panel_stripe.dart';

List<String> _stateLines(BuildContext context, StateRow row) {
  final l = context.l5e;
  final state = row.state;
  return [
    for (final m in state?.modifiers ?? const <PanelModifier>[])
      switch (m.kind) {
        PanelModifierKind.damageBonus => l.panelModifierDamage(formatModifier(m.value)),
        PanelModifierKind.attackBonus => l.panelModifierAttack(formatModifier(m.value)),
      },
    if (state?.rounds case final rounds?) l.panelStateRounds(rounds),
    if (row.endsOn == PanelEndsOn.turn) l.panelStateEndsOnTurn,
    if (row.endsOn == PanelEndsOn.encounter) l.panelStateEndsOnEncounter,
  ];
}

class StateRowView extends StatelessWidget {
  const StateRowView({super.key, required this.row, required this.panel});

  final StateRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final lines = _stateLines(context, row);
    final frame = PanelFrame(
      row: row,
      panel: panel,
      cost: usesText(context, row.costUses),
      subtitle: lines.isEmpty ? null : lines.join(' · '),
      action: row.active
          ? OutlinedButton(
              key: Key('${row.id}-end'),
              style: OutlinedButton.styleFrom(
                foregroundColor: tokens.oldGoldText,
                side: BorderSide(color: tokens.oldGold),
              ),
              onPressed: panel.canEdit ? () => panel.run(row, const {'end': true}) : null,
              child: Text(l.panelEnd),
            )
          : FilledButton(
              key: Key('${row.id}-use'),
              onPressed: panel.canEdit && row.available ? () => panel.run(row, const {}) : null,
              child: Text(row.label),
            ),
    );
    if (!row.active) return frame;
    return PanelStripe(key: Key('${row.id}-active'), tone: StripeTone.active, child: frame);
  }
}

class TargetRowView extends StatelessWidget {
  const TargetRowView({super.key, required this.row, required this.panel});

  final TargetRow row;
  final PanelContext panel;

  Future<void> _choose(BuildContext context) async {
    final spell = row.concentration?.spell;
    final confirm = panel.confirmConcentration;
    if (spell != null && confirm != null && !await confirm(context, spell)) return;
    if (!context.mounted) return;
    final name = await panel.pickTarget?.call(context, row.label);
    if (name == null || name.trim().isEmpty) return;
    await panel.run(row, {'name': name.trim()});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final dice = row.concentration?.dice;
    if (!row.active) {
      return PanelFrame(
        row: row,
        panel: panel,
        title: row.label,
        cost: usesText(context, row.costUses),
        action: FilledButton(
          key: Key('${row.id}-use'),
          onPressed: panel.canEdit && row.available ? () => _choose(context) : null,
          child: Text(l.panelTargetChoose),
        ),
      );
    }
    final concentrating = row.concentration != null;
    return PanelStripe(
      key: Key('${row.id}-active'),
      tone: StripeTone.magic,
      child: PanelFrame(
        row: row,
        panel: panel,
        title: concentrating ? l.panelTargetConcentration(row.label) : row.label,
        details: [
          Text(
            row.targetName ?? '',
            key: Key('${row.id}-target'),
            style: theme.textTheme.titleMedium,
          ),
          if (dice != null)
            CriticalDamageRoll(expression: dice, label: row.label, keyPrefix: row.id),
        ],
        action: TextButton(
          key: Key('${row.id}-end'),
          onPressed: panel.canEdit ? () => panel.run(row, const {'end': true}) : null,
          child: Text(l.panelTargetRemove),
        ),
      ),
    );
  }
}
