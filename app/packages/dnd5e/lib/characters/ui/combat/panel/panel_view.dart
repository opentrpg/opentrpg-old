import 'package:material_ui/material_ui.dart';

import 'panel_context.dart';
import 'panel_list_row.dart';
import 'panel_row_widgets.dart';
import 'panel_text_rows.dart';
import 'panel_rows.dart';

class PanelView extends StatelessWidget {
  const PanelView({super.key, required this.rows, required this.panel});

  final List<PanelRow> rows;
  final PanelContext panel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final row in rows) _rowWidget(row, panel)],
    );
  }
}

Widget _rowWidget(PanelRow row, PanelContext panel) => switch (row) {
  CounterRow() => CounterRowView(key: Key('${row.id}-row'), row: row, panel: panel),
  PoolRow() => PoolRowView(key: Key('${row.id}-row'), row: row, panel: panel),
  DieRow() => DieRowView(key: Key('${row.id}-row'), row: row, panel: panel),
  ActionRow() => ActionRowView(key: Key('${row.id}-row'), row: row, panel: panel),
  NoteRow() => NoteRowView(key: Key('${row.id}-row'), row: row, panel: panel),
  ListRow() => ListRowView(key: Key('${row.id}-row'), row: row, panel: panel),
};
