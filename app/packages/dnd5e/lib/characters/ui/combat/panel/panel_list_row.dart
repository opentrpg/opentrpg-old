import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import 'panel_context.dart';
import 'panel_frame.dart';
import 'panel_rows.dart';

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

  Widget _tile(BuildContext context, PanelItem item) {
    final detail = _detail(context, item);
    final key = Key('${row.id}-item-${item.id}');
    final description = item.description;
    if (description != null && description.isNotEmpty) {
      return ExpansionTile(
        key: key,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsets.zero,
        title: Text(item.name),
        trailing: detail == null ? null : Text(detail),
        expandedAlignment: Alignment.centerLeft,
        children: [Text(description, key: Key('${row.id}-description-${item.id}'))],
      );
    }
    return ListTile(
      key: key,
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: row.source == PanelListSource.spellbook ? _preparedMark(context, item) : null,
      title: Text(item.name),
      onTap: panel.openItem == null ? null : () => panel.openItem!(context, row, item),
      trailing: detail == null ? null : Text(detail),
    );
  }

  Widget _preparedMark(BuildContext context, PanelItem item) {
    final l = context.l5e;
    return Icon(
      item.prepared ? Icons.check_circle : Icons.circle_outlined,
      key: Key('${row.id}-prepared-${item.id}'),
      size: 20,
      semanticLabel: item.prepared ? l.panelItemPrepared : l.panelItemNotPrepared,
    );
  }

  Widget _rollTables(BuildContext context) => PanelFrame(
    row: row,
    panel: panel,
    actions: [
      for (final item in row.items)
        OutlinedButton.icon(
          key: Key('roll-table-open-${item.id}'),
          onPressed: panel.openItem == null ? null : () => panel.openItem!(context, row, item),
          icon: const AppIcon(AppIcons.dice, size: 18),
          label: Text(item.detail == null ? item.name : '${item.name} (${item.detail})'),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (row.source == PanelListSource.rollTables) {
      return row.items.isEmpty ? const SizedBox.shrink() : _rollTables(context);
    }
    final max = panel.preparedMax;
    final count = panel.preparedCount;
    return PanelFrame(
      row: row,
      panel: panel,
      details: [
        for (final entry in (row.values ?? const <String, String>{}).entries)
          Text(
            '${row.valueLabels?[entry.key] ?? entry.key}: ${entry.value}',
            key: Key('${row.id}-value-${entry.key}'),
          ),
        if (row.source == PanelListSource.spellbook && max != null && count != null)
          Text(context.l5e.panelPreparedCount(count, max), key: Key('${row.id}-prepared-count')),
        for (final item in row.items) _tile(context, item),
      ],
    );
  }
}
