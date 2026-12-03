import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../catalog/ui/detail_widgets.dart' show SectionTitle;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'sheet_editor_actions.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';

mixin SheetEditorOverrides
    on ConsumerState<SheetEditorForm>, SheetEditorFields, SheetEditorActions {
  Widget buildOverridesSection() {
    final l = context.l5e;
    final used = {for (final o in overrides) o.field};
    final shown = hpMode == HpMode.roll ? hpMaxRow : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.sheetEditorOverrides),
        Text(l.sheetEditorOverridesHint),
        const SizedBox(height: 8),
        for (var i = 0; i < overrides.length; i++)
          if (!identical(overrides[i], shown))
            Card(
              key: ObjectKey(overrides[i]),
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            style: controlTextStyle(context),
                            key: Key('override-field-$i'),
                            initialValue: overrides[i].field,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: l.sheetEditorOverrideField),
                            items: [
                              for (final f in overrideFieldList)
                                if (f == overrides[i].field || !used.contains(f))
                                  DropdownMenuItem(
                                    value: f,
                                    child: Text(
                                      overrideFieldLabel(l, f),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                            ],
                            onChanged: (value) => setState(() => overrides[i].field = value),
                          ),
                        ),
                        IconButton(
                          key: Key('override-remove-$i'),
                          tooltip: l.sheetEditorOverrideRemove,
                          onPressed: () {
                            final row = overrides.removeAt(i);
                            setState(() {});
                            WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
                          },
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    TextFormField(
                      key: Key('override-value-$i'),
                      controller: overrides[i].valueController,
                      keyboardType: const TextInputType.numberWithOptions(signed: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'-?[0-9]*'))],
                      decoration: InputDecoration(
                        labelText: l.sheetEditorOverrideValue,
                        helperText: (overrides[i].field ?? '').startsWith('spellcastingAbility.')
                            ? l.sheetEditorOverrideAbilityHint
                            : null,
                      ),
                      validator: (v) =>
                          int.tryParse((v ?? '').trim()) == null ? l.sheetEditorOverrideInt : null,
                    ),
                    TextFormField(
                      key: Key('override-note-$i'),
                      controller: overrides[i].noteController,
                      maxLength: 500,
                      decoration: InputDecoration(labelText: l.sheetEditorOverrideNote),
                    ),
                  ],
                ),
              ),
            ),
        OutlinedButton.icon(
          key: const Key('editor-add-override'),
          onPressed: used.length >= overrideFieldList.length ? null : addOverride,
          icon: const Icon(Icons.add),
          label: Text(l.sheetEditorOverrideAdd),
        ),
      ],
    );
  }
}
