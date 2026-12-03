import '../../../catalog/data/models.dart' show AbilityScoreMethodKind;
import '../../domain/character_format.dart';
import '../../domain/device_l10n.dart';
import '../../models.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_equipment_lines.dart';
import 'wizard_state_languages.dart';
import 'wizard_state_origin.dart';
import 'wizard_state_origin_errors.dart';
import 'wizard_state_personality.dart';
import 'wizard_state_scores.dart';
import 'wizard_state_spells.dart';
import 'wizard_state_steps.dart';

extension WizardStateValidation on WizardState {
  String? validate(int step) {
    final steps = this.steps;
    if (step < 0 || step >= steps.length) return null;
    final l = deviceDnd5eL10n();
    switch (steps[step]) {
      case WizardStep.name:
        final trimmed = name.trim();
        if (trimmed.isEmpty) return l.wizardControllerEnterName;
        if (trimmed.length > 100) return l.wizardControllerNameTooLong;
        return null;
      case WizardStep.race:
        if (raceIndex == null) return l.wizardControllerChooseRace;
        final race = this.race;
        if (race == null) return loadError ?? l.wizardControllerLoadingRace;
        if (race.subraces.isNotEmpty && subraceIndex == null) {
          return l.wizardControllerChooseSubrace;
        }
        return heightWeightError;
      case WizardStep.classChoice:
        if (classIndex == null) return l.wizardControllerChooseClass;
        if (classDetail == null) return loadError ?? l.wizardControllerLoadingClass;
        if (needsSubclass && subclassIndex == null) return l.wizardControllerChooseSubclass;
        return null;
      case WizardStep.abilities:
        return _validateAbilities();
      case WizardStep.background:
        final n = classSkillsToChoose;
        if (n > 0 && skills.length != n) {
          return l.wizardControllerChooseSkills(n);
        }
        final m = languagesToChoose;
        if (languages.length > m || distributeLanguages(languages.toList()) == null) {
          if (m == 0) return l.wizardControllerNoLanguages;
          return l.wizardControllerMaxLanguages(m);
        }
        return null;
      case WizardStep.personality:
        for (final kind in PersonalityKind.values) {
          if ((personalityText(kind)?.length ?? 0) > personalityTextMaxLength) {
            return l.wizardControllerKindTooLong(kind.labelOf(l), personalityTextMaxLength);
          }
        }
        if (backgroundDetail.trim().length > backgroundDetailMaxLength) {
          return l.wizardControllerDetailTooLong(backgroundDetailMaxLength);
        }
        return null;
      case WizardStep.origin:
        return originValidation;
      case WizardStep.starterFeat:
        if (originLoading || (originPlan == null && originError == null)) {
          return l.wizardControllerLoadingChoices;
        }
        if (originError != null) return originError;
        final starter = starterFeatChoice;
        return starter == null ? null : originChoiceError(starter) ?? starterSkillsError;
      case WizardStep.equipment:
        return equipmentError ?? trinketError;
      case WizardStep.spells:
        if (cantrips.length > maxCantrips) {
          return l.wizardControllerMaxCantrips(maxCantrips);
        }
        if (leveledSpells.length > maxSpells) {
          return l.wizardControllerMaxSpells(maxSpells);
        }
        if (hasSpellbook && preparedChosen.length > maxPrepared) {
          return l.wizardControllerMaxPrepared(maxPrepared);
        }
        return null;
      case WizardStep.review:
        return firstInvalidStep?.error;
    }
  }

  List<({WizardStep step, String error})> get invalidSteps {
    final steps = this.steps;
    return [
      for (var i = 0; i < steps.length - 1; i++)
        if (validate(i) case final error?) (step: steps[i], error: error),
    ];
  }

  ({WizardStep step, String error})? get firstInvalidStep => invalidSteps.firstOrNull;

  bool showsErrorsOf(WizardStep step) => step == WizardStep.review || checked.contains(step);

  String? _validateAbilities() {
    final l = deviceDnd5eL10n();
    final method = abilityMethod;
    switch (method?.kind) {
      case AbilityScoreMethodKind.pointBuy:
        if (pointBuySpent > method!.budget) return l.wizardControllerOverBudget(method.budget);
        return null;
      case AbilityScoreMethodKind.array:
        if (abilityKeys.any((k) => arrayScores[k] == null)) return l.wizardControllerAssignSix;
        return null;
      case AbilityScoreMethodKind.roll:
        if (rollValues == null) {
          return l.wizardControllerEnterSixRolls(method!.rollMin, method.rollMax);
        }
        if (abilityKeys.any((k) => rollAssignment[k] == null)) {
          return l.wizardControllerAssignSix;
        }
        return null;
      case null:
        if (abilityKeys.any((k) => !isTypedScore(manualScores[k]))) {
          return l.wizardControllerScoresRange(typedScoreMin, typedScoreMax);
        }
        return null;
    }
  }
}
