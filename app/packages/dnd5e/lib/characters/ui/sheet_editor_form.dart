import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show ClassSummary;
import '../../i18n/glossary.dart' show goldCoinLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../session/campaign_rules.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'sheet_editor_actions.dart';
import 'sheet_editor_classes.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_identity.dart';
import 'sheet_editor_overrides.dart';
import 'sheet_editor_patch.dart';
import 'sheet_editor_proficiencies.dart';

class SheetEditorForm extends ConsumerStatefulWidget {
  const SheetEditorForm({super.key, required this.character});

  final CharacterDetail character;

  @override
  ConsumerState<SheetEditorForm> createState() => _SheetEditorFormState();
}

class _SheetEditorFormState extends ConsumerState<SheetEditorForm>
    with
        SheetEditorFields,
        SheetEditorPatchBuilder,
        SheetEditorActions,
        SheetEditorIdentity,
        SheetEditorClasses,
        SheetEditorProficiencies,
        SheetEditorOverrides {
  @override
  void dispose() {
    disposeEditor();
    super.dispose();
  }

  Widget _saveLabel(Dnd5eLocalizations l) => Text(l.sheetEditorSave);

  List<HitPointMode> get _campaignModes =>
      ref.watch(campaignRulesControllerProvider(initial.campaignId)).value?.hitPointModes ??
      const [];

  bool _hpModeShown(HpMode m) {
    final modes = _campaignModes;
    return modes.isEmpty || m == initial.hpMode || modes.any((c) => c.mode == m && c.allowed);
  }

  String _hpModeLabel(HpMode m) =>
      _campaignModes.where((c) => c.mode == m).firstOrNull?.displayName ?? m.labelOf(context.l5e);

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final catalogClasses =
        ref.watch(classesProvider(initial.campaignId)).value ?? const <ClassSummary>[];
    final isActive = initial.status == CharacterStatus.active;
    final myRole = ref.watch(campaignDetailControllerProvider(initial.campaignId)).value?.myRole;
    final needsApproval = isActive && myRole != null && !myRole.isAtLeastDm;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.sheetEditorTitle),
        actions: [
          OfflineAware(
            builder: (context, canWrite) => TextButton(
              key: const Key('editor-save'),
              onPressed: saving || !canWrite ? null : save,
              child: _saveLabel(l),
            ),
          ),
        ],
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (needsApproval)
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(l.sheetEditorApprovalNotice),
                  ),
                ),
              SectionHeader.flush(l.sheetEditorIdentity),
              TextFormField(
                key: const Key('editor-name'),
                controller: nameController,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.sheetEditorName),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.sheetEditorNameRequired : null,
              ),
              buildRaceSection(),
              const SizedBox(height: 8),
              buildBackgroundAndAlignment(),
              const SizedBox(height: 12),
              buildHeightWeight(),
              SectionHeader.flush(l.sheetEditorHitPoints),
              SegmentedButton<HpMode>(
                key: const Key('editor-hp-mode'),
                showSelectedIcon: false,
                segments: [
                  for (final m in HpMode.values)
                    if (_hpModeShown(m)) ButtonSegment(value: m, label: Text(_hpModeLabel(m))),
                ],
                selected: {hpMode},
                onSelectionChanged: (s) => setState(() {
                  hpMode = s.first;
                  if (hpMode == HpMode.roll) ensureHpMaxRow();
                }),
              ),
              if (hpMode == HpMode.roll) buildHpMaxField(),
              buildAbilitiesSection(),
              buildClassesSection(catalogClasses),
              buildImprovementsSection(),
              buildProficienciesSection(),
              buildSpellsSection(catalogClasses),
              buildOverridesSection(),
              SectionHeader.flush(l.sheetEditorMoney),
              TextFormField(
                key: const Key('editor-gold'),
                controller: goldController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: InputDecoration(
                  labelText: l.sheetEditorMoneyLabel(goldCoinLabel),
                  suffixText: goldCoinLabel,
                ),
                validator: (v) =>
                    goldTextToCopper(v ?? '') == null ? l.sheetEditorMoneyInvalid : null,
              ),
              SectionHeader.flush(l.sheetEditorNotesSection),
              TextFormField(
                key: const Key('editor-notes'),
                controller: notesController,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.sheetEditorNotes,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('editor-backstory'),
                controller: backstoryController,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.sheetEditorBackstory,
                  alignLabelWithHint: true,
                ),
              ),
              ...buildPersonalitySection(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OfflineAware(
                  builder: (context, canWrite) => FilledButton(
                    key: const Key('editor-save-bottom'),
                    onPressed: saving || !canWrite ? null : save,
                    child: _saveLabel(l),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
