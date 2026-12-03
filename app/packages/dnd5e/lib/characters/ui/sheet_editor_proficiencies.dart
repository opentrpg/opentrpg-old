import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/models.dart' show ClassSummary, titleFromIndex;
import '../../catalog/domain/catalog_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/spell_category.dart';
import '../dnd5e_characters_controller.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'character_tabs.dart' show titleFromSpellIndex;
import 'sheet_editor_actions.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';

mixin SheetEditorProficiencies
    on ConsumerState<SheetEditorForm>, SheetEditorFields, SheetEditorActions {
  Widget buildProficienciesSection() {
    final l = context.l5e;
    final titleStyle = Theme.of(context).textTheme.titleSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetEditorProficiencies),
        Text(l.sheetEditorSaves, style: titleStyle),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final k in abilityKeys)
              FilterChip(
                key: Key('save-prof-$k'),
                label: Text(abilityLabel(l, k)),
                selected: saveProf.contains(k),
                onSelected: (on) => setState(() => on ? saveProf.add(k) : saveProf.remove(k)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l.sheetEditorSkills, style: titleStyle),
        for (final s in skills)
          Row(
            key: Key('skill-row-${s.index}'),
            children: [
              Checkbox(
                key: Key('skill-prof-${s.index}'),
                value: skillProf.contains(s.index),
                onChanged: (on) => setState(() {
                  if (on ?? false) {
                    skillProf.add(s.index);
                  } else {
                    skillProf.remove(s.index);
                    skillExpertise.remove(s.index);
                  }
                }),
              ),
              Expanded(
                child: Text(
                  s.ability.isEmpty ? s.label : '${s.label} (${abilityAbbreviation(l, s.ability)})',
                ),
              ),
              Text(l.sheetEditorExpertise),
              Checkbox(
                key: Key('skill-exp-${s.index}'),
                value: skillExpertise.contains(s.index),
                onChanged: skillProf.contains(s.index)
                    ? (on) => setState(
                        () => (on ?? false)
                            ? skillExpertise.add(s.index)
                            : skillExpertise.remove(s.index),
                      )
                    : null,
              ),
            ],
          ),
      ],
    );
  }

  Widget buildSpellsSection(List<ClassSummary> catalog) {
    final l = context.l5e;
    final info = ref.watch(spellInfoProvider(spellInfoKey(spells.map((s) => s.spellIndex)))).value;
    final myRole = ref.watch(campaignDetailControllerProvider(initial.campaignId)).value?.myRole;
    final canPrepare = initial.status != CharacterStatus.active || (myRole?.isAtLeastDm ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetEditorSpells),
        if (spells.isEmpty) Text(l.sheetEditorNoSpells),
        for (var i = 0; i < spells.length; i++)
          Builder(
            builder: (context) {
              final s = spells[i];
              final spell = info?[s.spellIndex];
              final level = s.level ?? spell?.level;
              return ListTile(
                key: Key('spell-row-${s.spellIndex}'),
                contentPadding: EdgeInsets.zero,
                leading: SpellCategoryIcon(s.category ?? spell?.category),
                title: Text(s.name ?? spell?.name ?? titleFromSpellIndex(s.spellIndex)),
                subtitle: Text(
                  [
                    if (level != null) spellLevelLabel(l, level),
                    titleFromIndex(s.classIndex),
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (s.alwaysPrepared)
                      Text(l.sheetEditorAlways)
                    else if (!canPrepare)
                      Text(s.isPrepared ? l.sheetEditorPrepared : l.sheetEditorNotPrepared)
                    else ...[
                      Text(l.sheetEditorPrepared),
                      Checkbox(
                        key: Key('spell-prepared-${s.spellIndex}'),
                        value: s.isPrepared,
                        onChanged: (on) => setState(
                          () => spells[i] = CharacterSpell(
                            spellIndex: s.spellIndex,
                            classIndex: s.classIndex,
                            isPrepared: on ?? false,
                            alwaysPrepared: s.alwaysPrepared,
                            name: s.name,
                            level: s.level,
                            category: s.category,
                          ),
                        ),
                      ),
                    ],
                    IconButton(
                      key: Key('spell-remove-${s.spellIndex}'),
                      tooltip: l.sheetEditorRemoveSpell,
                      onPressed: () => setState(() => spells.removeAt(i)),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('editor-add-spell'),
          onPressed: () => addSpells(catalog),
          icon: const Icon(Icons.search),
          label: Text(l.sheetEditorFindSpells),
        ),
      ],
    );
  }
}
