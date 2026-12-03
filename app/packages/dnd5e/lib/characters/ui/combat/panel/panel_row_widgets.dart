import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import 'critical_damage_roll.dart';
import 'panel_block_widgets.dart';
import 'panel_context.dart';
import 'panel_frame.dart';
import 'panel_rows.dart';

String? usesText(BuildContext context, PanelUses? uses) =>
    uses == null ? null : context.l5e.panelUses(uses.remaining, uses.max);

class CounterRowView extends StatelessWidget {
  const CounterRowView({super.key, required this.row, required this.panel});

  final CounterRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) => PanelFrame(
    row: row,
    panel: panel,
    cost: usesText(context, row.uses),
    action: CounterControls(row: row, uses: row.uses, panel: panel),
  );
}

class PoolRowView extends StatefulWidget {
  const PoolRowView({super.key, required this.row, required this.panel});

  final PoolRow row;
  final PanelContext panel;

  @override
  State<PoolRowView> createState() => _PoolRowViewState();
}

class _PoolRowViewState extends State<PoolRowView> {
  int _amount = 1;

  Widget _button(PanelTarget target, int amount) {
    final row = widget.row;
    final l = context.l5e;
    final enabled = widget.panel.canEdit && amount > 0;
    void run() => widget.panel.run(row, {'amount': amount, 'target': target.name});
    final label = Text(target == PanelTarget.self ? l.panelPoolSelf : l.panelPoolOther);
    final key = Key('${row.id}-use-${target.name}');
    return target == PanelTarget.self
        ? FilledButton(key: key, onPressed: enabled ? run : null, child: label)
        : FilledButton.tonal(
            key: key,
            style: tonalButtonStyle(context),
            onPressed: enabled ? run : null,
            child: label,
          );
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final panel = widget.panel;
    final remaining = row.remaining;
    final spend = row.spend;
    final amount = switch (spend) {
      FixedSpend() => spend.amount,
      SliderSpend() => remaining <= 0 ? 0 : _amount.clamp(1, remaining),
    };
    return PanelFrame(
      row: row,
      panel: panel,
      cost: usesText(context, row.uses),
      details: [
        if (spend is SliderSpend && remaining > 1)
          Row(
            children: [
              Expanded(
                child: Slider(
                  key: Key('${row.id}-slider'),
                  min: 1,
                  max: remaining.toDouble(),
                  divisions: remaining - 1,
                  value: amount.toDouble(),
                  label: '$amount',
                  onChanged: panel.canEdit ? (v) => setState(() => _amount = v.round()) : null,
                ),
              ),
              Text('$amount', key: Key('${row.id}-amount')),
            ],
          ),
      ],
      actions: [for (final target in row.targets) _button(target, amount)],
    );
  }
}

class DieRowView extends StatelessWidget {
  const DieRowView({super.key, required this.row, required this.panel});

  final DieRow row;
  final PanelContext panel;

  Future<void> _spend(BuildContext context) async {
    final results = await panel.runForResults(row, const {});
    if (results == null || !context.mounted) return;
    final dice = results.where((r) => r.kind == 'die').firstOrNull?.dice;
    await rollAndShow(context, dice ?? row.expression, label: panel.titleOf(row));
  }

  Widget? _action(BuildContext context) {
    final l = context.l5e;
    if (row.resource != null) {
      final left = row.uses?.remaining ?? 1;
      return FilledButton(
        key: Key('${row.id}-use'),
        onPressed: panel.canEdit && left > 0 ? () => _spend(context) : null,
        child: Text(l.panelDieSpend),
      );
    }
    if (row.crit) return null;
    return FilledButton.icon(
      key: Key('${row.id}-roll'),
      onPressed: () => rollAndShow(context, row.expression, label: panel.titleOf(row)),
      icon: const AppIcon(AppIcons.dice),
      label: Text(l.panelRollDie(row.expression)),
    );
  }

  @override
  Widget build(BuildContext context) => PanelFrame(
    row: row,
    panel: panel,
    cost: usesText(context, row.uses),
    details: [
      Text(row.bonus == null ? row.die : '${row.die} (${row.bonus})', key: Key('${row.id}-die')),
      if (row.crit)
        CriticalDamageRoll(
          expression: row.expression,
          label: panel.titleOf(row),
          keyPrefix: row.id,
        ),
    ],
    action: _action(context),
  );
}
