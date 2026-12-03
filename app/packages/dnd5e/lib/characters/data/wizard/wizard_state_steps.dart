import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_origin.dart';
import 'wizard_state_spells.dart';

extension WizardStateSteps on WizardState {
  List<WizardStep> get steps => [
    for (final s in WizardStep.values)
      if ((s != WizardStep.spells || hasSpellStep) &&
          (s != WizardStep.origin || needsOriginStep) &&
          (s != WizardStep.starterFeat || offersStarterFeat))
        s,
  ];

  WizardStep get currentStep => steps[step.clamp(0, steps.length - 1)];

  List<WizardStep> get railSteps => [
    for (final s in WizardStep.values)
      if (s != WizardStep.starterFeat || offersStarterFeat) s,
  ];

  bool notApplicable(WizardStep s) => switch (s) {
    WizardStep.spells => classDetail != null && !hasSpellStep,
    WizardStep.origin =>
      race != null && classDetail != null && background != null && !needsOriginStep,
    _ => false,
  };

  int get railIndex => railSteps.indexOf(currentStep);
}
