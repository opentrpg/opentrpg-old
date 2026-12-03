import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';

int? _resourceAt(ClassResource resource, ClassLevel level) {
  final byLevel = resource.maxByLevel;
  if (byLevel != null) {
    final reached = byLevel.keys.where((k) => k <= level.level);
    return reached.isEmpty ? null : byLevel[reached.reduce((a, b) => a > b ? a : b)];
  }
  const prefix = 'classSpecific:';
  if (resource.max.startsWith(prefix)) {
    final value = level.classSpecific[resource.max.substring(prefix.length)];
    return value is num ? value.toInt() : int.tryParse('$value');
  }
  return null;
}

class ClassLevelTable extends StatelessWidget {
  const ClassLevelTable({super.key, required this.detail});

  final ClassDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final levels = detail.levels;
    final showCantrips = levels.any((lv) => lv.cantripsKnown != null);
    final showSpellsKnown = levels.any((lv) => lv.spellsKnown != null);
    final resourceColumns = [
      for (final r in detail.resources)
        if (levels.any((lv) => _resourceAt(r, lv) != null)) r,
    ];
    final slotColumns = detail.hasSpellSlots
        ? [
            for (var i = 0; i < 9; i++)
              if (levels.any((lv) => lv.spellSlots[i] > 0)) i,
          ]
        : const <int>[];

    return HorizontalScrollHint(
      key: const Key('class-level-table'),
      child: DataTable(
        columnSpacing: 16,
        dataRowMinHeight: 40,
        dataRowMaxHeight: double.infinity,
        columns: [
          DataColumn(label: Text(l.catalogLevel), numeric: true),
          DataColumn(label: Text(l.catalogClassProficiencyBonusShort), numeric: true),
          DataColumn(label: Text(l.catalogTraits)),
          if (showCantrips) DataColumn(label: Text(l.catalogClassCantrips), numeric: true),
          if (showSpellsKnown) DataColumn(label: Text(l.catalogSpells), numeric: true),
          for (final r in resourceColumns) DataColumn(label: Text(r.name), numeric: true),
          for (final i in slotColumns)
            DataColumn(label: Text(l.catalogClassSlotLevel(i + 1)), numeric: true),
        ],
        rows: [
          for (final lv in levels)
            DataRow(
              key: ValueKey('level-row-${lv.level}'),
              cells: [
                DataCell(Text('${lv.level}')),
                DataCell(Text(lv.profBonus == null ? '—' : '+${lv.profBonus}')),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        lv.features.isEmpty ? '—' : lv.features.map((f) => f.name).join(', '),
                      ),
                    ),
                  ),
                ),
                if (showCantrips) DataCell(Text(lv.cantripsKnown?.toString() ?? '—')),
                if (showSpellsKnown) DataCell(Text(lv.spellsKnown?.toString() ?? '—')),
                for (final r in resourceColumns)
                  DataCell(
                    Text(
                      _resourceAt(r, lv)?.toString() ?? '—',
                      key: Key('resource-${lv.level}-${r.key}'),
                    ),
                  ),
                for (final i in slotColumns)
                  DataCell(
                    Text(
                      lv.spellSlots[i] == 0 ? '—' : '${lv.spellSlots[i]}',
                      key: Key('slot-${lv.level}-${i + 1}'),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
