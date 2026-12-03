import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../catalog/data/catalog_controllers.dart';
import '../../../../catalog/data/models.dart' show RollTable;
import '../../../../catalog/ui/roll_table_widgets.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../combat_rows.dart';
import '../panel/panel_rows.dart';

class PanelRollTables extends ConsumerWidget {
  const PanelRollTables({super.key, required this.row, required this.subclassIndex});

  final ListRow row;
  final String? subclassIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final subclass = subclassIndex;
    if (subclass == null) {
      return Text(l.combatPanelListUnavailable, key: Key('${row.id}-unavailable'));
    }
    final tables = ref.watch(rollTablesProvider(subclass)).value ?? const <RollTable>[];
    if (tables.isEmpty) return const SizedBox.shrink();
    return CombatActionRow(
      key: Key('${row.id}-tables'),
      icon: AppIcons.dice,
      title: l.sorcererSubclassTables,
      subtitle: l.sorcererSubclassTablesHint,
      actions: [
        for (final table in tables)
          OutlinedButton.icon(
            key: Key('roll-table-open-${table.key}'),
            onPressed: () => showRollTableSheet(context, table),
            icon: const Icon(Icons.casino_outlined, size: 18),
            label: Text(table.name),
          ),
      ],
    );
  }
}
