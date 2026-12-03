import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../catalog/data/models.dart' show titleFromIndex;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import 'sheet_editor_rows.dart';

class CatalogDropdown extends StatelessWidget {
  const CatalogDropdown({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.loading = false,
  });

  final Key fieldKey;
  final String label;
  final String? value;
  final List<CatalogOption> options;
  final bool loading;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final items = [...options];
    if (value != null && !items.any((o) => o.index == value)) {
      items.add((index: value!, name: alignmentLabel(l, titleFromIndex(value!))));
    }
    return DropdownButtonFormField<String?>(
      style: controlTextStyle(context),
      key: ValueKey('$fieldKey|$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: loading ? l.sheetEditorLoading : null,
      ),
      items: [
        DropdownMenuItem<String?>(value: null, child: Text(l.sheetEditorUnchosen)),
        for (final o in items)
          DropdownMenuItem<String?>(
            value: o.index,
            child: Text(o.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
