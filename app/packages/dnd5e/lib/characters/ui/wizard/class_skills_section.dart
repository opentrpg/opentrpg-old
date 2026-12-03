import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show Skill;
import '../../../catalog/domain/catalog_format.dart';
import '../../../catalog/ui/condition_sheet.dart' show showInfoSheet;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';

TextStyle? proficiencyCounterStyle(BuildContext context, bool invalid) {
  final theme = Theme.of(context);
  return invalid
      ? theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)
      : theme.textTheme.bodySmall;
}

class ClassSkillsSection extends ConsumerWidget {
  const ClassSkillsSection({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final skillCatalog = ref.watch(skillsProvider).value ?? const <String, Skill>{};
    final choices = state.classDetail?.skillChoices;
    if (choices == null || choices.choose <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final skillsToChoose = state.classSkillsToChoose;
    final granted = state.backgroundSkills;
    final showErrors = state.showsErrorsOf(WizardStep.background);
    final invalid = showErrors && skillsToChoose > 0 && state.skills.length != skillsToChoose;
    final delta = state.starterSkillChoicesDelta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.wizardClassSkillsTitle, padding: const EdgeInsets.only(top: 20, bottom: 4)),
        Text(
          l.wizardClassSkillsCounter(state.skills.length, skillsToChoose),
          key: const Key('wizard-skills-counter'),
          style: proficiencyCounterStyle(context, invalid),
        ),
        if (delta != 0)
          Text(
            delta < 0 ? l.wizardClassSkillsDeltaMinus(-delta) : l.wizardClassSkillsDeltaPlus(delta),
            key: const Key('wizard-skills-delta'),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 8),
        SelectionGrid(
          onToggle: controller.toggleSkill,
          items: [
            for (final skill in choices.from)
              SelectionItem(
                id: skill,
                tileKey: Key('skill-$skill'),
                infoKey: Key('skill-info-$skill'),
                onInfo: skillCatalog[skill] == null
                    ? null
                    : () => _showSkill(context, skill, skillCatalog[skill]!),
                label: skillLabel(l, skill),
                caption: granted.contains(skill)
                    ? l.wizardSkillFromBackground
                    : abilityAbbreviation(l, skillAbilities[skill] ?? ''),
                state: granted.contains(skill)
                    ? SelectionState.locked
                    : state.skills.contains(skill)
                    ? SelectionState.selected
                    : state.skills.length >= skillsToChoose
                    ? SelectionState.blocked
                    : SelectionState.available,
              ),
          ],
        ),
      ],
    );
  }
}

void _showSkill(BuildContext context, String index, Skill skill) {
  final ability = skillAbilities[index] ?? skill.ability;
  showInfoSheet(
    context,
    key: Key('skill-sheet-$index'),
    title: skillLabel(context.l5e, index, skill.name),
    subtitle: ability == null
        ? null
        : context.l5e.wizardSkillAbility(abilityLabel(context.l5e, ability)),
    description: skill.description,
  );
}
