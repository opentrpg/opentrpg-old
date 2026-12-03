import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/catalog_providers.dart';
import '../../catalog/data/models.dart' show AbilityScoreMethodKind, ClassSummary;
import '../../catalog/domain/catalog_format.dart';
import '../../dnd5e_routes.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'class_row_tile.dart';
import 'sheet_editor_actions.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';

mixin SheetEditorClasses on ConsumerState<SheetEditorForm>, SheetEditorFields, SheetEditorActions {
  Widget buildAbilitiesSection() {
    final l = context.l5e;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetEditorBaseScores),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final k in abilityKeys)
              SizedBox(
                width: 96,
                child: TextFormField(
                  key: Key('base-$k'),
                  controller: baseControllers[k],
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: abilityLabel(l, k)),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return (n == null || n < 1 || n > 30) ? l.sheetEditorScoreRange : null;
                  },
                ),
              ),
          ],
        ),
        for (final method in [...?ref.watch(abilityScoreMethodsProvider(initial.campaignId)).value])
          if (method.kind == AbilityScoreMethodKind.pointBuy)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                key: Key('editor-point-buy-${method.index}'),
                onPressed: () => pointBuy(method),
                icon: const Icon(Icons.calculate_outlined),
                label: Text(method.displayName),
              ),
            ),
      ],
    );
  }

  Widget buildClassesSection(List<ClassSummary> catalog) {
    final l = context.l5e;
    final total = totalLevel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetEditorClasses),
        for (var i = 0; i < classes.length; i++)
          ClassRowTile(
            key: ObjectKey(classes[i]),
            index: i,
            row: classes[i],
            catalog: catalog,
            usedByOthers: {
              for (var j = 0; j < classes.length; j++)
                if (j != i) classes[j].classIndex,
            },
            onClassChanged: (value) => onClassChosen(i, value),
            onLevelChanged: (value) => setState(() => classes[i].level = value),
            onSubclassChanged: (value) => setState(() => classes[i].subclassIndex = value),
            onRemove: () {
              setState(() => classes.removeAt(i));
              if (i == 0 && classes.isNotEmpty && classes.first.classIndex != null) {
                applyMainClassSaves(classes.first.classIndex!);
              }
            },
          ),
        Row(
          children: [
            OutlinedButton.icon(
              key: const Key('editor-add-class'),
              onPressed: classes.length >= catalog.length && catalog.isNotEmpty
                  ? null
                  : () => addClass(catalog),
              icon: const Icon(Icons.add),
              label: Text(l.sheetEditorAddClass),
            ),
            const SizedBox(width: 12),
            Text(
              l.sheetEditorTotalLevel(total),
              key: const Key('editor-total-level'),
              style: TextStyle(
                color: total > 20 ? Theme.of(context).colorScheme.error : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (total > widget.character.totalLevel)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.sheetEditorLevelHint,
              key: const Key('editor-level-hint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget buildImprovementsSection() {
    final l = context.l5e;
    final choices =
        widget.character.choices.where((c) => c.kind == 'AsiOrFeat' && c.replaced.isEmpty).toList()
          ..sort((a, b) => a.level.compareTo(b.level));
    if (choices.isEmpty) return const SizedBox.shrink();
    final multiclass = widget.character.classes.length > 1;
    String summary(CharacterChoice c) {
      if (c.feat case final feat?) {
        return c.ability == null
            ? feat.name
            : l.sheetEditorImprovementFeat(feat.name, abilityAbbreviation(l, c.ability!));
      }
      return [
        for (final e in c.asi.entries) l.sheetEditorImprovementAsi(e.value, abilityName(l, e.key)),
      ].join(', ');
    }

    String where(CharacterChoice c) {
      final cls = widget.character.classes.where((k) => k.classIndex == c.classIndex).firstOrNull;
      return multiclass && cls != null
          ? l.sheetEditorImprovementClass(cls.className, c.level)
          : l.sheetEditorImprovementLevel(c.level);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetEditorImprovements),
        for (final c in choices)
          Padding(
            key: Key('editor-improvement-${c.id}'),
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(l.sheetEditorImprovementLine(where(c), summary(c))),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('editor-retrain'),
          onPressed: () => context.push(Dnd5eRoutes.retraining(widget.character.id)),
          icon: const Icon(Icons.swap_horiz),
          label: Text(l.sheetEditorRetrain),
        ),
      ],
    );
  }
}
