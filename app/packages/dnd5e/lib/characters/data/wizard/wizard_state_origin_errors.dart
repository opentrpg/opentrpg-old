import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/device_l10n.dart';
import '../../models.dart';
import 'wizard_state.dart';
import 'wizard_state_origin.dart';
import 'wizard_support.dart';

extension WizardStateOriginErrors on WizardState {
  String? originChoiceError(OriginChoice choice) {
    final l = deviceDnd5eL10n();
    final answer = originAnswerOf(choice);
    if (choice.kind == OriginChoiceKind.feat) {
      final feat = answer.feat == null ? null : choice.option(answer.feat!);
      if (feat == null) {
        return choice.required == 0 ? null : l.wizardControllerChooseFeat(choice.name);
      }
      final increase = feat.abilityIncrease;
      if (increase != null && increase.needsPick && answer.ability == null) {
        return l.wizardControllerChooseAbility(choice.name, feat.name);
      }
      return _removedSavesError(l, choice, feat, answer);
    }
    final picks = answer.picks.where((p) => p.trim().isNotEmpty).length;
    if (picks < choice.required) {
      return l.wizardControllerMissingChoices(choice.name, choice.required - picks);
    }
    return null;
  }

  String? _removedSavesError(
    Dnd5eLocalizations l,
    OriginChoice choice,
    LevelUpOption feat,
    OriginAnswer answer,
  ) {
    final remove = feat.removeSavingThrows;
    if (remove == null || !remove.asks) return null;
    if (answer.removedSavingThrows.length == remove.choose) return null;
    return l.wizardControllerChooseSaves(choice.name, remove.choose, feat.name);
  }

  int get starterSkillChoicesDelta {
    final choice = starterFeatChoice;
    if (choice == null) return 0;
    final feat = originAnswerOf(choice).feat;
    return feat == null ? 0 : choice.option(feat)?.skillChoicesDelta ?? 0;
  }

  int get classSkillsToChoose {
    final choose = classDetail?.skillChoices.choose ?? 0;
    if (choose <= 0) return 0;
    final total = choose + starterSkillChoicesDelta;
    return total < 0 ? 0 : total;
  }

  String? get starterSkillsError {
    if (starterSkillChoicesDelta == 0) return null;
    final n = classSkillsToChoose;
    if (skills.length == n) return null;
    return deviceDnd5eL10n().wizardControllerStarterSkills(n);
  }

  String? get originValidation {
    final l = deviceDnd5eL10n();
    if (originLoading) return l.wizardControllerLoadingChoices;
    if (originError != null) return originError;
    if (originPlan == null) return l.wizardControllerLoadingChoices;
    for (final c in visibleOriginChoices) {
      final error = originChoiceError(c);
      if (error != null) return error;
    }
    return null;
  }
}
