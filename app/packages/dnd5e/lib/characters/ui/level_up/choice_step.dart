import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../models.dart';
import '../choice_grant_line.dart';
import '../linked_choice_line.dart';
import 'level_up_feat_panel.dart';
import 'level_up_improvement_picker.dart';
import 'level_up_option_list.dart';
import 'level_up_selection_text.dart';
import 'level_up_widgets.dart';

class LevelUpChoiceStep extends ConsumerWidget {
  const LevelUpChoiceStep({super.key, required this.characterId, required this.choiceKey});

  final String characterId;
  final String choiceKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(levelUpControllerProvider(characterId));
    final controller = ref.read(levelUpControllerProvider(characterId).notifier);
    final choice = state.choiceOf(choiceKey);
    if (choice == null) return const SizedBox.shrink();
    final selection = state.selectionOf(choice.key);
    final needed = state.neededPicks(choice);
    final theme = Theme.of(context);
    final isImprovement = choice.kind == LevelChoiceKind.asiOrFeat;
    final link = choice.linkedTo;
    final same = link?.isSame ?? false;
    final linked = state.linkedAnswer(choice);
    final picked = choice.freeText
        ? selection.selected.where((s) => s.trim().isNotEmpty).length
        : selection.selected.length;

    return LevelUpStepList(
      children: [
        SectionHeader(
          choice.displayName,
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(
            choice.note.isNotEmpty
                ? choice.note
                : choice.replacementOnly
                ? l.levelUpChoiceReplaceOptional
                : null,
            rich: choice.note.isNotEmpty,
            warning: choice.warning,
          ),
          trailing: isImprovement || same
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    choice.replacementOnly && needed == 0
                        ? l.levelUpChoiceReplaceTag(choice.replace?.count ?? 1)
                        : l.levelUpChoiceCount(picked, needed),
                    key: Key('levelup-count-${choice.key}'),
                    style: theme.textTheme.titleMedium?.merge(AppTypography.numeric),
                  ),
                ),
        ),
        if (choice.label != null || choice.fixed.isNotEmpty)
          ChoiceGrantLine(
            key: Key('levelup-fixed-${choice.key}'),
            label: choice.label,
            fixed: choice.fixed.isEmpty
                ? null
                : l.levelUpChoiceFixed(choice.fixed.map((f) => f.name).join(', ')),
          ),
        if (link != null)
          LinkedChoiceLine(
            key: Key('levelup-linked-${choice.key}'),
            link: link,
            source: state.linkedChoice(choice)?.displayName ?? link.choiceKey,
            value: same && linked != null ? choice.option(linked)?.name ?? linked : linked,
          ),
        if (same)
          const SizedBox.shrink()
        else if (isImprovement && choice.isReplacement)
          LevelUpFeatPanel(
            state: state,
            choice: choice,
            selection: selection,
            controller: controller,
          )
        else if (isImprovement)
          LevelUpImprovementPicker(characterId: characterId, choice: choice)
        else if (choice.freeText)
          for (var i = 0; i < needed; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: TextFormField(
                key: Key('levelup-text-${choice.key}-$i'),
                initialValue: i < selection.selected.length ? selection.selected[i] : '',
                decoration: InputDecoration(
                  labelText: switch (choice.kind) {
                    LevelChoiceKind.language => l.levelUpChoiceLanguage(i + 1),
                    LevelChoiceKind.tool => l.levelUpChoiceTool(i + 1),
                    _ => l.levelUpChoiceOther(i + 1),
                  },
                ),
                onChanged: (value) => controller.setText(choice, i, value),
              ),
            )
        else
          LevelUpOptionList(
            state: state,
            choice: choice,
            selection: selection,
            controller: controller,
          ),
        if (choice.replace case final replace?
            when choice.known.isNotEmpty && !choice.isReplacement) ...[
          SectionHeader(
            l.levelUpChoiceReplaceKnown,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          Text(
            replacePolicyText(l, replace),
            key: Key('levelup-replace-policy-${choice.key}'),
            style: theme.textTheme.bodySmall,
          ),
          Text(l.levelUpChoiceReplaceHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final known in choice.known)
                ChoiceChip(
                  key: Key('levelup-replace-${choice.key}-${known.index}'),
                  label: Text(known.name),
                  selected: selection.replaced.contains(known.index),
                  onSelected: (_) => controller.toggleReplaced(choice, known.index),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
