import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/models.dart' show AbilityScoreMethod, ClassSummary;
import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_characters_controller.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'point_buy_dialog.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';
import 'sheet_editor_patch.dart';
import 'sheet_editor_rows.dart';
import 'spell_picker_page.dart';

mixin SheetEditorActions
    on ConsumerState<SheetEditorForm>, SheetEditorFields, SheetEditorPatchBuilder {
  Future<void> pointBuy(AbilityScoreMethod method) async {
    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (_) => PointBuyDialog(method: method),
    );
    if (result == null) return;
    setState(() {
      for (final k in abilityKeys) {
        baseControllers[k]!.text = '${result[k]}';
      }
    });
  }

  void onClassChosen(int row, String classIndex) {
    setState(() {
      classes[row]
        ..classIndex = classIndex
        ..subclassIndex = null;
    });
    if (row == 0) applyMainClassSaves(classIndex);
  }

  Future<void> applyMainClassSaves(String classIndex) async {
    try {
      final detail = await ref.read(catalogRepositoryProvider).classDetail(classIndex);
      if (!mounted || classes.isEmpty || classes.first.classIndex != classIndex) return;
      setState(() {
        saveProf
          ..clear()
          ..addAll(detail.savingThrows.map(abilityKeyOf).where(abilityKeys.contains));
      });
    } catch (_) {
      return;
    }
  }

  void addClass(List<ClassSummary> catalog) {
    final used = {for (final c in classes) c.classIndex};
    final free = catalog.where((c) => !used.contains(c.index)).firstOrNull;
    final row = EditorClassRow(classIndex: free?.index);
    setState(() => classes.add(row));
    if (classes.length == 1 && free != null) applyMainClassSaves(free.index);
  }

  Future<void> addSpells(List<ClassSummary> catalog) async {
    final casters = <SpellPickerClass>[
      for (final row in classes)
        if (row.classIndex != null &&
            (catalog.where((c) => c.index == row.classIndex).firstOrNull?.isSpellcaster ?? false))
          (
            classIndex: row.classIndex!,
            className: catalog.firstWhere((c) => c.index == row.classIndex).name,
            level: row.level,
          ),
    ];
    if (casters.isEmpty) {
      showAppMessage(context, context.l5e.sheetEditorAddCasterFirst);
      return;
    }
    final picked = await Navigator.of(context).push<List<CharacterSpell>>(
      MaterialPageRoute(
        builder: (_) => SpellPickerPage(
          classes: casters,
          chosen: {for (final s in spells) s.spellIndex},
          campaignId: initial.campaignId,
        ),
      ),
    );
    if (picked == null || picked.isEmpty) return;
    setState(() => spells.addAll(picked));
  }

  void addOverride() {
    final used = {for (final o in overrides) o.field};
    final free = overrideFieldList.where((f) => !used.contains(f)).firstOrNull;
    if (free == null) return;
    setState(() => overrides.add(EditorOverrideRow(field: free)));
  }

  Future<void> save() async {
    if (saving) return;
    if (!formKey.currentState!.validate()) return;
    final l = context.l5e;
    final problem = structuralError();
    if (problem != null) {
      showAppMessage(context, problem);
      return;
    }
    final patch = buildPatch();
    if (patch.isEmpty) {
      showAppMessage(context, l.sheetEditorNoChanges);
      context.pop();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => saving = true);
    try {
      final result = await ref
          .read(dnd5eCharacterControllerProvider(initial.id).notifier)
          .saveSheet(patch);
      showAppMessageWith(messenger, switch (result) {
        Saved() => l.sheetEditorSaved,
        PendingApproval() => l.sheetEditorSentToDm,
      });
      if (mounted) router.pop();
    } catch (error) {
      showAppMessageWith(messenger, describeCharacterError(error));
      if (mounted) setState(() => saving = false);
    }
  }
}
