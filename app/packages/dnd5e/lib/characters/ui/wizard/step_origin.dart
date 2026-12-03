import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../models.dart';
import '../level_up/level_up_widgets.dart' show LevelUpNote;
import '../linked_choice_line.dart';
import '../origin_choices_widgets.dart';
import 'step_basics.dart' show stepPadding;

class OriginStep extends ConsumerWidget {
  const OriginStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);

    if (state.originError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.originError!, key: const Key('origin-error'), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('origin-retry'),
                onPressed: controller.loadOrigin,
                icon: const Icon(Icons.refresh),
                label: Text(l.wizardRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (state.originLoading || state.originPlan == null) {
      return const Center(child: CircularProgressIndicator(key: Key('origin-loading')));
    }
    final choices = state.visibleOriginChoices;
    return ListView(
      key: const Key('step-origin'),
      padding: stepPadding,
      children: [
        SectionHeader(
          state.originStepTitleOf(l),
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(state.originStepSubtitleOf(l)),
        ),
        if (choices.isEmpty) Text(l.wizardOriginNothing),
        for (final choice in choices) ...[
          if (choice.linkedTo case final link?)
            Padding(
              key: link.isSame ? Key('origin-choice-${choice.key}') : null,
              padding: EdgeInsets.only(bottom: link.isSame ? 20 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (link.isSame)
                    Text(choice.name, style: Theme.of(context).textTheme.titleMedium),
                  LinkedChoiceLine(
                    key: Key('origin-linked-${choice.key}'),
                    link: link,
                    source: state.originLinkedChoice(choice)?.name ?? link.choiceKey,
                    value: _linkedValue(choice, state.originLinkedAnswer(choice)),
                  ),
                ],
              ),
            ),
          if (!(choice.linkedTo?.isSame ?? false))
            OriginChoiceView(
              choice: choice,
              answer: state.originAnswerOf(choice),
              isAvailable: (option) => state.isOriginOptionVisibleIn(choice, option),
              onToggle: (index) => controller.toggleOriginOption(choice, index),
              onText: (slot, text) => controller.setOriginText(choice, slot, text),
              onFeat: (index) => controller.selectOriginFeat(choice, index),
              onFeatAbility: (ability) => controller.setOriginFeatAbility(choice, ability),
              onRemovedSave: (ability) => controller.toggleOriginRemovedSave(choice, ability),
            ),
        ],
      ],
    );
  }

  String? _linkedValue(OriginChoice choice, String? answer) =>
      answer == null || !(choice.linkedTo?.isSame ?? false)
      ? answer
      : choice.option(answer)?.name ?? answer;
}
