import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'proficiencies_section.dart';
import 'sheet_tab_support.dart';
import 'skill_row.dart';

class SkillsTab extends StatelessWidget {
  const SkillsTab({super.key, required this.character});

  final CharacterDetail character;

  static const _skillAbilities = ['str', 'dex', 'int', 'wis', 'cha'];

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final skillGroups = [
      for (final ability in _skillAbilities)
        (
          ability: ability,
          skills:
              [
                for (final skill in character.sheet.skills)
                  if (abilityKeyOf(skill.ability) == ability) skill,
              ]..sort(
                (a, b) => skillLabel(l, a.index, a.name).compareTo(skillLabel(l, b.index, b.name)),
              ),
        ),
    ];
    final passives = [
      ('passivePerception', l.sheetSkillsPerception, character.sheet.passivePerception),
      ('passiveInvestigation', l.sheetSkillsInvestigation, character.sheet.passiveInvestigation),
      ('passiveInsight', l.sheetSkillsInsight, character.sheet.passiveInsight),
    ];
    return SheetTabList(
      children: [
        SectionHeader.flush(l.sheetSkillsTitle),
        Text(l.sheetSkillsHint, key: const Key('skills-hint'), style: theme.textTheme.bodySmall),
        for (final group in skillGroups)
          if (group.skills.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 2),
              child: Text(
                '${abilityLabel(l, group.ability)} '
                '${formatModifier(character.sheet.ability(group.ability).modifier)}',
                key: Key('skills-group-${group.ability}'),
                style: theme.textTheme.labelLarge,
              ),
            ),
            for (final skill in group.skills) SkillRow(character: character, skill: skill),
          ],
        SectionHeader.flush(l.sheetSkillsPassives),
        Wrap(
          key: const Key('passives'),
          spacing: 16,
          runSpacing: 4,
          children: [
            for (final (key, label, value) in passives)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$label ', style: theme.textTheme.bodyMedium),
                  StatValue(
                    statKey: key,
                    textKey: Key('passive-$key'),
                    title: l.sheetSkillsPassiveTitle(label),
                    text: '$value',
                    breakdown: character.sheet.breakdown(key),
                    style: sheetNumeric(theme.textTheme.bodyLarge),
                  ),
                ],
              ),
          ],
        ),
        if (character.proficiencies.any(
          (p) => p.type != ProficiencyType.skill && p.type != ProficiencyType.savingThrow,
        ))
          ProficienciesSection(character: character),
      ],
    );
  }
}
