import 'package:material_ui/material_ui.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../pip_row.dart';
import 'panel_choice.dart';
import 'panel_context.dart';
import 'panel_frame.dart';
import 'panel_row_widgets.dart';
import 'panel_rows.dart';

Future<void> usePanelRow(BuildContext context, PanelRow row, PanelContext panel) async {
  if (effectsOf(row).any((e) => e.needsChoice)) {
    await runChoiceAction(context, row, panel);
    return;
  }
  await panel.run(row, const {});
}

class CounterControls extends StatelessWidget {
  const CounterControls({super.key, required this.row, required this.uses, required this.panel});

  final PanelRow row;
  final PanelUses uses;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final restore = row.resource == null ? null : panel.restoreFor?.call(row.resource!);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          key: Key('${row.id}-minus'),
          tooltip: l.resourcesSpendOne,
          onPressed: panel.canEdit && uses.remaining > 0
              ? () => usePanelRow(context, row, panel)
              : null,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          key: Key('${row.id}-plus'),
          tooltip: l.resourcesRestoreOne,
          onPressed: panel.canEdit && restore != null && uses.used > 0
              ? () => restore(context)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class BoxesRowView extends StatelessWidget {
  const BoxesRowView({super.key, required this.row, required this.panel});

  final BoxesRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final name = panel.titleOf(row);
    final title = row.die == null ? name : l.panelBoxesTitleDie(name, row.die!);
    final uses = row.uses;
    if (!row.asBoxes) {
      return PanelFrame(
        row: row,
        panel: panel,
        title: title,
        cost: usesText(context, uses),
        action: CounterControls(row: row, uses: uses, panel: panel),
      );
    }
    final restore = panel.restoreFor?.call(row.resource!);
    return PanelFrame(
      row: row,
      panel: panel,
      title: title,
      details: [
        PipRow(
          key: Key('${row.id}-boxes'),
          total: uses.max,
          filled: uses.remaining,
          semanticLabel: l.panelBoxesSemantics(title, uses.remaining, uses.max),
          onTap: panel.canEdit && uses.remaining > 0
              ? () => usePanelRow(context, row, panel)
              : null,
          onLongPress: panel.canEdit && restore != null && uses.used > 0
              ? () => restore(context)
              : null,
        ),
      ],
    );
  }
}

class StoredRollsRowView extends StatelessWidget {
  const StoredRollsRowView({super.key, required this.row, required this.panel});

  final StoredRollsRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    return PanelFrame(
      row: row,
      panel: panel,
      details: [
        if (row.pending)
          Text(l.panelStoredRollsPending(row.die ?? ''), key: Key('${row.id}-pending'))
        else if (row.rolls.isEmpty)
          Text(l.panelStoredRollsEmpty, key: Key('${row.id}-empty'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, value) in row.rolls.indexed)
                Tooltip(
                  message: l.panelStoredRollUse(value),
                  child: OutlinedButton(
                    key: Key('${row.id}-roll-$i'),
                    onPressed: panel.canEdit ? () => panel.run(row, {'value': value}) : null,
                    child: Text('$value', style: theme.textTheme.titleMedium),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
