import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../catalog/data/catalog_controllers.dart';
import '../../../../catalog/data/models.dart' show RollTable;
import '../../../../catalog/ui/roll_table_widgets.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import 'flexible_casting_row.dart';
import 'panel_support.dart';

export 'flexible_casting_row.dart';

const sorcererPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final points = findResource(panel.character, 'sorcery-points');
  return [
    PanelText(
      builder: (context, l) => ClassResourceCountRow(
        panel: panel,
        resource: points,
        keyPrefix: 'sorcerer-points',
        title: l.sorcererPoints,
        label: l.sorcererPointsLabel,
        icon: AppIcons.sparkles,
        minLevel: 2,
        subtitle: panel.level >= 3 ? l.sorcererPointsMetamagic : l.sorcererPointsFlexible,
      ),
    ),
    if (panel.level >= 2) FlexibleCastingRow(panel: panel, points: points),
  ];
}

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final subclass = panel.character.classes
      .where((k) => k.classIndex == panel.classIndex)
      .firstOrNull
      ?.subclassIndex;
  final tables = subclass == null
      ? const <RollTable>[]
      : ref.watch(rollTablesProvider(subclass)).value ?? const <RollTable>[];
  return [
    if (tables.isNotEmpty)
      Builder(
        builder: (context) => CombatActionRow(
          icon: AppIcons.dice,
          title: context.l5e.sorcererSubclassTables,
          subtitle: context.l5e.sorcererSubclassTablesHint,
          actions: [
            for (final table in tables)
              OutlinedButton.icon(
                key: Key('roll-table-open-${table.key}'),
                onPressed: () => showRollTableSheet(context, table),
                icon: const Icon(Icons.casino_outlined, size: 18),
                label: Text(table.name),
              ),
          ],
        ),
      ),
  ];
}
