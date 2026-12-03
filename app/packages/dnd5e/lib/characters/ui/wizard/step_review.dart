import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'review_lines.dart';
import 'review_section_card.dart';
import 'step_basics.dart' show stepPadding;
import 'wizard_step_info.dart';

class ReviewStep extends ConsumerStatefulWidget {
  const ReviewStep({super.key, required this.args});

  final WizardArgs args;

  @override
  ConsumerState<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends ConsumerState<ReviewStep> {
  late final _notes = TextEditingController(
    text: ref.read(characterWizardControllerProvider(widget.args)).notes,
  );

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String _ownerText(Dnd5eLocalizations l, WizardState state) {
    final campaign = ref.watch(campaignDetailControllerProvider(widget.args.campaignId)).value;
    final auth = ref.watch(authControllerProvider);
    final me = auth is AuthSignedIn ? auth.user : null;
    if (!(campaign?.myRole.isAtLeastDm ?? false)) return me?.displayName ?? l.wizardReviewPlayer;
    final ownerId = state.owner?.userId;
    if (ownerId == null) return l.wizardReviewNpc;
    return campaign?.members.where((m) => m.userId == ownerId).firstOrNull?.displayName ??
        l.wizardReviewOtherPlayer;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(widget.args));
    final controller = ref.read(characterWizardControllerProvider(widget.args).notifier);
    final steps = state.steps;
    final errors = {for (final e in state.invalidSteps) e.step: e.error};

    Widget section(WizardStep step, List<String> lines) => ReviewSectionCard(
      step: step,
      title: step.titleIn(l, state),
      lines: lines,
      error: errors[step],
      onEdit: () => controller.goTo(steps.indexOf(step)),
    );

    return ListView(
      key: const Key('step-review'),
      padding: stepPadding,
      children: [
        section(WizardStep.name, reviewNameLines(l, state, _ownerText(l, state))),
        section(WizardStep.race, reviewRaceLines(l, state)),
        section(WizardStep.classChoice, reviewClassLines(l, state)),
        section(WizardStep.abilities, reviewAbilityLines(l, state)),
        section(WizardStep.background, reviewBackgroundLines(l, state)),
        section(WizardStep.personality, reviewPersonalityLines(l, state)),
        if (steps.contains(WizardStep.starterFeat))
          section(WizardStep.starterFeat, reviewStarterFeatLines(l, state)),
        section(WizardStep.equipment, reviewEquipmentLines(l, state)),
        if (steps.contains(WizardStep.spells))
          section(WizardStep.spells, reviewSpellLines(l, state)),
        if (steps.contains(WizardStep.origin))
          section(WizardStep.origin, reviewOriginLines(l, state)),
        const SizedBox(height: 8),
        TextField(
          key: const Key('wizard-notes'),
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(labelText: l.wizardReviewNotes),
          onChanged: controller.setNotes,
        ),
      ],
    );
  }
}
