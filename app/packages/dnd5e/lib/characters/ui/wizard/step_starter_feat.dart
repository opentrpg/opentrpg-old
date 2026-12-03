import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../level_up/level_up_widgets.dart' show LevelUpNote;
import '../origin_choices_widgets.dart';
import 'step_basics.dart' show stepPadding;

class StarterFeatStep extends ConsumerWidget {
  const StarterFeatStep({super.key, required this.args});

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
              Text(
                state.originError!,
                key: const Key('starter-feat-error'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('starter-feat-retry'),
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
      return const Center(child: CircularProgressIndicator(key: Key('starter-feat-loading')));
    }
    final choice = state.starterFeatChoice;
    return ListView(
      key: const Key('step-starter-feat'),
      padding: stepPadding,
      children: [
        SectionHeader(
          l.wizardStarterFeatTitle,
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(l.wizardStarterFeatSubtitle),
        ),
        if (choice == null)
          Text(l.wizardStarterFeatNone, key: const Key('starter-feat-none'))
        else
          OriginChoiceView(
            choice: choice,
            answer: state.originAnswerOf(choice),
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
