import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show ClassSummary, titleFromIndex;
import '../../l10n/dnd5e_l10n.dart';
import 'sheet_editor_rows.dart';

class ClassRowTile extends ConsumerWidget {
  const ClassRowTile({
    super.key,
    required this.index,
    required this.row,
    required this.catalog,
    required this.usedByOthers,
    required this.onClassChanged,
    required this.onLevelChanged,
    required this.onSubclassChanged,
    required this.onRemove,
  });

  final int index;
  final EditorClassRow row;
  final List<ClassSummary> catalog;
  final Set<String?> usedByOthers;
  final ValueChanged<String> onClassChanged;
  final ValueChanged<int> onLevelChanged;
  final ValueChanged<String?> onSubclassChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final classIndex = row.classIndex;
    final detail = classIndex == null ? null : ref.watch(classDetailProvider(classIndex)).value;
    final unlock = detail?.subclassLevel ?? 0;
    final showSubclass = row.subclassIndex != null || (unlock > 0 && row.level >= unlock);

    final options = [
      for (final c in catalog)
        if (c.index == classIndex || !usedByOthers.contains(c.index))
          (index: c.index, name: c.displayName),
    ];
    if (classIndex != null && !options.any((o) => o.index == classIndex)) {
      options.add((index: classIndex, name: titleFromIndex(classIndex)));
    }
    final subclasses = [
      for (final s in detail?.subclasses ?? const []) (index: s.index, name: s.displayName),
    ];
    final subclassIndex = row.subclassIndex;
    if (subclassIndex != null && !subclasses.any((s) => s.index == subclassIndex)) {
      subclasses.add((index: subclassIndex, name: titleFromIndex(subclassIndex)));
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    style: controlTextStyle(context),
                    key: Key('class-select-$index'),
                    initialValue: classIndex,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.sheetEditorClass),
                    items: [
                      for (final o in options)
                        DropdownMenuItem(
                          value: o.index,
                          child: Text(o.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) onClassChanged(value);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int>(
                    style: controlTextStyle(context),
                    key: Key('class-level-$index'),
                    initialValue: row.level,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.sheetEditorLevel),
                    items: [
                      for (var n = 1; n <= 20; n++) DropdownMenuItem(value: n, child: Text('$n')),
                    ],
                    onChanged: (value) {
                      if (value != null) onLevelChanged(value);
                    },
                  ),
                ),
                IconButton(
                  key: Key('class-remove-$index'),
                  tooltip: l.sheetEditorRemoveClass,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (showSubclass)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: DropdownButtonFormField<String?>(
                  style: controlTextStyle(context),
                  key: Key('class-subclass-$index'),
                  initialValue: row.subclassIndex,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.sheetEditorSubclass),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(l.sheetEditorNoSubclass)),
                    for (final s in subclasses)
                      DropdownMenuItem<String?>(
                        value: s.index,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: onSubclassChanged,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
