import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';

extension WizardStepInfo on WizardStep {
  String titleOf(Dnd5eLocalizations l) => switch (this) {
    WizardStep.name => l.wizardStepName,
    WizardStep.race => l.wizardStepRace,
    WizardStep.classChoice => l.wizardStepClass,
    WizardStep.abilities => l.wizardStepAbilities,
    WizardStep.background => l.wizardStepBackground,
    WizardStep.personality => l.wizardStepPersonality,
    WizardStep.origin => l.wizardStepOrigin,
    WizardStep.starterFeat => l.wizardStepStarterFeat,
    WizardStep.equipment => l.wizardStepEquipment,
    WizardStep.spells => l.wizardStepSpells,
    WizardStep.review => l.wizardStepReview,
  };

  String titleIn(Dnd5eLocalizations l, WizardState state) =>
      this == WizardStep.origin ? state.originStepLabelOf(l) : titleOf(l);

  String reviewError(Dnd5eLocalizations l, WizardState state, String error) =>
      l.wizardStepError(titleIn(l, state), _lowerFirst(error));

  AppIcons get icon => switch (this) {
    WizardStep.name => AppIcons.quill,
    WizardStep.race => AppIcons.hood,
    WizardStep.classChoice => AppIcons.sword,
    WizardStep.abilities => AppIcons.dice,
    WizardStep.background => AppIcons.book,
    WizardStep.personality => AppIcons.heart,
    WizardStep.origin => AppIcons.compass,
    WizardStep.starterFeat => AppIcons.sparkles,
    WizardStep.equipment => AppIcons.backpack,
    WizardStep.spells => AppIcons.spellbook,
    WizardStep.review => AppIcons.scroll,
  };
}

String _lowerFirst(String text) {
  if (text.length < 2 || text.contains(': ')) return text;
  final second = text[1];
  if (second.toUpperCase() == second && second.toLowerCase() != second) return text;
  return text[0].toLowerCase() + text.substring(1);
}

String? wizardStepError(Dnd5eLocalizations l, WizardState state) {
  final current = state.currentStep;
  if (current == WizardStep.review) {
    if (state.firstInvalidStep case (:final step, :final error)) {
      return step.reviewError(l, state, error);
    }
    return null;
  }
  if (!state.showsErrorsOf(current)) return null;
  if ((current == WizardStep.origin || current == WizardStep.starterFeat) && state.originLoading) {
    return null;
  }
  return state.validate(state.step);
}
