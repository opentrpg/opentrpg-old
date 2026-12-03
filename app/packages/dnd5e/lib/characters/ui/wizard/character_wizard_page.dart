import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'step_abilities.dart';
import 'step_basics.dart';
import 'step_equipment.dart';
import 'step_origin.dart';
import 'step_personality.dart';
import 'step_proficiencies.dart';
import 'step_review.dart';
import 'step_spells.dart';
import 'step_starter_feat.dart';
import 'wizard_bottom_bar.dart';
import 'wizard_discard_dialog.dart';
import 'wizard_progress_rail.dart';
import 'wizard_step_info.dart';

export 'wizard_bottom_bar.dart';
export 'wizard_progress_rail.dart';
export 'wizard_step_info.dart';

class CharacterWizardPage extends ConsumerStatefulWidget {
  const CharacterWizardPage({super.key, required this.campaignId, this.ownerUserId});

  final String campaignId;
  final String? ownerUserId;

  @override
  ConsumerState<CharacterWizardPage> createState() => _CharacterWizardPageState();
}

class _CharacterWizardPageState extends ConsumerState<CharacterWizardPage> {
  final _pages = PageController();
  int? _attemptedStep;
  bool _submitting = false;
  String? _submitError;
  bool _advancing = false;
  String? _advanceError;

  WizardArgs get _args => (campaignId: widget.campaignId, ownerUserId: widget.ownerUserId);

  CharacterWizardController get _controller =>
      ref.read(characterWizardControllerProvider(_args).notifier);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_advancing) return;
    final before = ref.read(characterWizardControllerProvider(_args));
    final step = before.step;
    final validation = before.validate(step);
    final warning = before.currentStep == WizardStep.personality ? before.personalityWarning : null;
    setState(() => _advancing = true);
    final error = await _controller.advance();
    if (!mounted) return;
    if (error == null && warning != null) {
      showAppMessage(context, warning, key: const Key('personality-next-warning'));
    }
    setState(() {
      _advancing = false;
      _attemptedStep = error == null ? null : step;
      _advanceError = error != null && error != validation ? error : null;
    });
  }

  Future<void> _submit() async {
    final step = ref.read(characterWizardControllerProvider(_args)).step;
    if (_controller.validate(step) != null) return;
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final id = await _controller.submit();
      if (!mounted) return;
      context.pushReplacement(AppRoutes.character(id));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = problemMessage(error) ?? describeCharacterError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(_args));
    ref.listen(characterWizardControllerProvider(_args).select((s) => s.step), (_, step) {
      if (_pages.hasClients) {
        _pages.animateToPage(
          step,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
    final steps = state.steps;
    final step = state.step.clamp(0, steps.length - 1);
    final current = steps[step];
    final error = (_attemptedStep == step ? _advanceError : null) ?? wizardStepError(l, state);

    return PopScope(
      canPop: !_controller.isDirty || _submitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmWizardDiscard(context)) {
          await _controller.discardDraft();
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.wizardTitle)),
        body: Column(
          children: [
            WizardProgressRail(
              steps: state.railSteps,
              current: state.railIndex,
              label: (s) => s.titleIn(l, state),
              notApplicable: state.notApplicable,
              onTap: (s) {
                final i = steps.indexOf(s);
                if (i >= 0 && i < step) _controller.goTo(i);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l.wizardStepCounter(
                    state.railIndex + 1,
                    state.railSteps.length,
                    current.titleIn(l, state),
                  ),
                  key: const Key('wizard-step-title'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            Expanded(
              child: ClipRect(
                key: const Key('wizard-pages'),
                child: PageView.builder(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: steps.length,
                  itemBuilder: (context, i) => _buildStep(steps[i]),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: WizardBottomBar(
          error: error,
          submitError: _submitError,
          isFirst: step == 0,
          isLast: step == steps.length - 1,
          submitting: _submitting,
          advancing: _advancing,
          onBack: _controller.back,
          onNext: _next,
          onSubmit: _submit,
        ),
      ),
    );
  }

  Widget _buildStep(WizardStep step) => switch (step) {
    WizardStep.name => NameStep(args: _args),
    WizardStep.race => RaceStep(args: _args),
    WizardStep.classChoice => ClassStep(args: _args),
    WizardStep.abilities => AbilitiesStep(args: _args),
    WizardStep.background => BackgroundStep(args: _args),
    WizardStep.personality => PersonalityStep(args: _args),
    WizardStep.origin => OriginStep(args: _args),
    WizardStep.starterFeat => StarterFeatStep(args: _args),
    WizardStep.equipment => EquipmentStep(args: _args),
    WizardStep.spells => SpellsStep(args: _args),
    WizardStep.review => ReviewStep(args: _args),
  };
}
