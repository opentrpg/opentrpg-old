import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../level_up/level_up_widgets.dart' show LevelUpHeading;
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
        LevelUpHeading(state.originStepTitleOf(l), subtitle: state.originStepSubtitleOf(l)),
        if (choices.isEmpty) Text(l.wizardOriginNothing),
        for (final choice in choices)
          OriginChoiceView(
            choice: choice,
            answer: state.originAnswerOf(choice),
            isAvailable: state.isOriginOptionVisible,
            onToggle: (index) => controller.toggleOriginOption(choice, index),
            onText: (slot, text) => controller.setOriginText(choice, slot, text),
            onFeat: (index) => controller.selectOriginFeat(choice, index),
            onFeatAbility: (ability) => controller.setOriginFeatAbility(choice, ability),
            onRemovedSave: (ability) => controller.toggleOriginRemovedSave(choice, ability),
          ),
      ],
    );
  }
}
