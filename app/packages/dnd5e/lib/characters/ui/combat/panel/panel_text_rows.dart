import 'package:flutter/material.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import 'panel_context.dart';
import 'panel_frame.dart';
import 'panel_row_widgets.dart';
import 'panel_rows.dart';

class ActionRowView extends StatelessWidget {
  const ActionRowView({super.key, required this.row, required this.panel});

  final ActionRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) => PanelFrame(
    row: row,
    panel: panel,
    title: panel.titleOf(row),
    cost: usesText(context, row.remaining, row.max),
    details: [if (row.active) Text(context.l5e.panelActive, key: Key('${row.id}-active'))],
    action: FilledButton(
      key: Key('${row.id}-use'),
      onPressed: panel.canEdit && row.available ? () => panel.run(row, const {}) : null,
      child: Text(row.label),
    ),
  );
}

class NoteRowView extends StatelessWidget {
  const NoteRowView({super.key, required this.row, required this.panel});

  final NoteRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    final values = row.values;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(row.text, key: Key('${row.id}-text')),
          if (values != null)
            for (final entry in values.entries)
              Text('${entry.key}: ${entry.value}', key: Key('${row.id}-value-${entry.key}')),
        ],
      ),
    );
  }
}

class ListRowView extends StatelessWidget {
  const ListRowView({super.key, required this.row, required this.panel});

  final ListRow row;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) => panel.listBuilder(context, row);
}
