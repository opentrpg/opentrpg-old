import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/ui/height_weight_fields.dart';

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/ui/detail_widgets.dart' show SectionTitle;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'catalog_dropdown.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';

mixin SheetEditorIdentity on ConsumerState<SheetEditorForm>, SheetEditorFields {
  Widget buildHeightWeight() {
    return HeightWeightFields(
      key: const Key('editor-height-weight'),
      campaignId: initial.campaignId,
      keyPrefix: 'editor',
      initialHeight: heightText,
      initialWeight: weightText,
      raceIndex: raceIndex,
      subraceIndex: subraceIndex,
      onHeightChanged: (text) => heightText = text,
      onWeightChanged: (text) => weightText = text,
    );
  }

  Widget personalityField(Key key, TextEditingController controller, String label, int max) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        controller: controller,
        minLines: 1,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
        validator: (v) =>
            (v ?? '').trim().length > max ? context.l5e.sheetEditorMaxChars(max) : null,
      ),
    );
  }

  List<Widget> buildPersonalitySection() {
    final l = context.l5e;
    return [
      SectionTitle(l.sheetEditorPersonality),
      personalityField(
        const Key('editor-personality-traits'),
        traitsController,
        l.sheetEditorTraits,
        personalityTextMaxLength,
      ),
      personalityField(
        const Key('editor-ideals'),
        idealsController,
        l.sheetEditorIdeal,
        personalityTextMaxLength,
      ),
      personalityField(
        const Key('editor-bonds'),
        bondsController,
        l.sheetEditorBond,
        personalityTextMaxLength,
      ),
      personalityField(
        const Key('editor-flaws'),
        flawsController,
        l.sheetEditorFlaw,
        personalityTextMaxLength,
      ),
      personalityField(
        const Key('editor-background-detail'),
        backgroundDetailController,
        l.sheetEditorBackgroundDetail,
        backgroundDetailMaxLength,
      ),
    ];
  }

  Widget buildRaceSection() {
    final l = context.l5e;
    final races = ref.watch(racesProvider(initial.campaignId));
    final raceDetail = raceIndex == null ? null : ref.watch(raceDetailProvider(raceIndex!));
    return Column(
      children: [
        CatalogDropdown(
          fieldKey: const Key('editor-race'),
          label: l.sheetEditorRace,
          value: raceIndex,
          options: races.value?.map((r) => (index: r.index, name: r.name)).toList() ?? const [],
          loading: races.isLoading,
          onChanged: (value) => setState(() {
            if (value != raceIndex) subraceIndex = null;
            raceIndex = value;
          }),
        ),
        const SizedBox(height: 8),
        CatalogDropdown(
          fieldKey: const Key('editor-subrace'),
          label: l.sheetEditorSubrace,
          value: subraceIndex,
          options:
              raceDetail?.value?.subraces.map((s) => (index: s.index, name: s.name)).toList() ??
              const [],
          loading: raceDetail?.isLoading ?? false,
          onChanged: (value) => setState(() => subraceIndex = value),
        ),
        SwitchListTile(
          key: const Key('editor-racial-bonuses'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.sheetEditorRacialBonuses),
          value: applyRacial,
          onChanged: (value) => setState(() => applyRacial = value),
        ),
      ],
    );
  }

  Widget buildBackgroundAndAlignment() {
    final l = context.l5e;
    final backgrounds = ref.watch(backgroundsProvider(initial.campaignId));
    return Column(
      children: [
        CatalogDropdown(
          fieldKey: const Key('editor-background'),
          label: l.sheetEditorBackground,
          value: backgroundIndex,
          options:
              backgrounds.value?.map((b) => (index: b.index, name: b.name)).toList() ?? const [],
          loading: backgrounds.isLoading,
          onChanged: (value) => setState(() => backgroundIndex = value),
        ),
        const SizedBox(height: 8),
        CatalogDropdown(
          fieldKey: const Key('editor-alignment'),
          label: l.sheetEditorAlignment,
          value: alignment,
          options: [for (final a in alignmentNames) (index: a, name: alignmentLabel(l, a))],
          onChanged: (value) => setState(() => alignment = value),
        ),
      ],
    );
  }

  Widget buildHpMaxField() {
    final l = context.l5e;
    final row = hpMaxRow;
    if (row == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          key: const Key('editor-hp-max-add'),
          onPressed: () => setState(ensureHpMaxRow),
          child: Text(l.sheetEditorHpMaxAdd),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: 240,
        child: TextFormField(
          key: const Key('editor-hp-max'),
          controller: row.valueController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l.sheetEditorHpMax,
            helperText: l.sheetEditorHpNow(initial.sheet.hitPointsMax),
          ),
          validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1 ? l.sheetEditorHpInvalid : null,
        ),
      ),
    );
  }
}
