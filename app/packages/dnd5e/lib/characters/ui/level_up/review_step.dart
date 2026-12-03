import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../domain/class_theme.dart';
import 'hit_points_step.dart' show hitPointsPreview;
import 'level_up_review_widgets.dart';
import 'level_up_selection_text.dart';
import 'level_up_widgets.dart';

export 'level_up_selection_text.dart';

class LevelUpReviewStep extends ConsumerWidget {
  const LevelUpReviewStep({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(levelUpControllerProvider(characterId));
    final controller = ref.read(levelUpControllerProvider(characterId).notifier);
    final plan = state.plan;
    if (plan == null) return const SizedBox.shrink();
    final steps = state.steps;
    final theme = Theme.of(context);
    final selectedClass = plan.selectedClass;
    final className = classLabelOf(plan.classIndex, selectedClass?.name ?? plan.classIndex);

    Widget row(LevelUpStep step, String title, String? value, {String? error}) {
      final index = steps.indexOf(step);
      return LevelUpReviewRow(
        key: Key('levelup-review-${step.id}'),
        title: title,
        value: value ?? l.levelUpReviewUnset,
        error: error,
        onEdit: index < 0 ? null : () => controller.goTo(index),
        editKey: Key('levelup-edit-${step.id}'),
      );
    }

    return LevelUpStepList(
      children: [
        SectionHeader(
          l.levelUpStepReview,
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(l.levelUpReviewSubtitle(plan.targetLevel)),
        ),
        row(
          LevelUpStep.classChoice,
          l.levelUpStepClass,
          '$className ${plan.classLevel}',
          error: state.validate(steps.indexOf(LevelUpStep.classChoice)),
        ),
        row(
          LevelUpStep.hitPoints,
          l.levelUpStepHitPoints,
          state.hitPointsRolled == null
              ? null
              : '1d${plan.hitDie}: ${state.hitPointsRolled} '
                    '${hitPointsPreview(l, rolled: state.hitPointsRolled, conModifier: plan.conModifier)}',
          error: state.validate(steps.indexOf(LevelUpStep.hitPoints)),
        ),
        for (final choice in state.visibleChoices)
          row(
            LevelUpStep.choice(choice.key),
            choice.displayName,
            describeSelection(l, state, choice) ??
                (choice.replacementOnly
                    ? l.levelUpReviewNoReplacement
                    : choice.required == 0
                    ? l.levelUpReviewNothingOptional
                    : null),
            error: state.validateChoice(choice),
          ),
        LevelUpNewFeatures(features: plan.newFeaturesFor(state.subclassIndex)),
        if (plan.spellcasting?.preparesSpells ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              key: const Key('levelup-prepare-note'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_stories, size: 18, color: context.tokens.arcane),
                const SizedBox(width: 8),
                Expanded(child: Text(l.levelUpReviewPrepareNote, style: theme.textTheme.bodySmall)),
              ],
            ),
          ),
        if (state.submitError != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              state.submitError!,
              key: const Key('levelup-submit-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
