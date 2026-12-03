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
    cost: usesText(context, row.uses),
    details: [if (row.active) Text(context.l5e.panelActive, key: Key('${row.id}-active'))],
    action: FilledButton(
      key: Key('${row.id}-use'),
      onPressed: panel.canEdit && row.available && !row.needsChoice
          ? () => panel.run(row, const {})
          : null,
      child: Text(row.label),
    ),
    actions: [
      if (row.active && row.endable)
        OutlinedButton(
          key: Key('${row.id}-end'),
          onPressed: panel.canEdit ? () => panel.run(row, const {'end': true}) : null,
          child: Text(context.l5e.panelEnd),
        ),
    ],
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
              Text(entry.value, key: Key('${row.id}-value-${entry.key}')),
        ],
      ),
    );
  }
}

class ListRowView extends StatelessWidget {
  const ListRowView({super.key, required this.row, required this.panel});

  final ListRow row;
  final PanelContext panel;

  String? _detail(BuildContext context, PanelItem item) {
    final detail = item.detail;
    final l = context.l5e;
    if (detail == null || detail.isEmpty) return null;
    return switch (row.source) {
      PanelListSource.beasts => l.panelItemChallenge(detail),
      PanelListSource.spellbook =>
        detail == '0' ? l.spellbookCantrip : l.panelItemSpellLevel(detail),
      _ => detail,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (row.source == PanelListSource.rollTables) return panel.listBuilder(context, row);
    return PanelFrame(
      row: row,
      panel: panel,
      details: [
        for (final item in row.items)
          ListTile(
            key: Key('${row.id}-item-${item.id}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(item.name),
            trailing: switch (_detail(context, item)) {
              final detail? => Text(detail),
              null => null,
            },
          ),
      ],
    );
  }
}
