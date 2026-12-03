import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../domain/device_l10n.dart';
import '../../models.dart';
import 'level_up_selection.dart';
import 'level_up_state.dart';
import 'level_up_state_rules.dart';

extension LevelUpValidation on LevelUpState {
  String? validateChoice(LevelUpChoice choice) {
    final selection = selectionOf(choice.key);
    if (choice.kind == LevelChoiceKind.asiOrFeat) return validateImprovement(choice, selection);
    final l = deviceDnd5eL10n();
    final picks = choice.freeText
        ? selection.selected.where((s) => s.trim().isNotEmpty).length
        : selection.selected.length;
    final needed = neededPicks(choice);
    if (picks != needed) {
      return choice.freeText
          ? l.levelUpControllerEnterValues(needed)
          : l.levelUpControllerChooseOptions(needed);
    }
    if (!choice.freeText) {
      for (final index in selection.selected) {
        final option = choice.option(index);
        if (option != null && !option.eligible) {
          return l.levelUpControllerNotEligible(
            option.name,
            option.reason ?? l.levelUpControllerRequirementsFallback,
          );
        }
        if (option != null && !isAvailableIn(choice, option)) {
          return l.levelUpControllerDependsOnOther(option.name);
        }
      }
    }
    return null;
  }

  bool featMode(LevelUpChoice choice, LevelUpSelection selection) =>
      choice.isReplacement || selection.mode == ImprovementMode.feat;

  String? validateImprovement(LevelUpChoice choice, LevelUpSelection selection) {
    final l = deviceDnd5eL10n();
    if (choice.required == 0 && selection.isEmpty) return null;
    if (!featMode(choice, selection)) {
      final values = selection.asi.values.where((v) => v != 0);
      final overCap = selection.asi.entries.any(
        (e) => e.value > 0 && naturalScore(e.key) + e.value > maxScore(e.key),
      );
      if (selection.asiTotal != improvementPoints || values.any((v) => v < 0) || overCap) {
        final caps = {
          for (final a in const ['str', 'dex', 'con', 'int', 'wis', 'cha']) maxScore(a),
        };
        final cap = caps.length == 1 ? '${caps.first}' : l.levelUpControllerTheirMaximum;
        return l.levelUpControllerSpreadPoints(improvementPoints, cap);
      }
      return null;
    }
    final feat = selection.feat == null ? null : choice.option(selection.feat!);
    if (feat == null) return l.levelUpControllerChooseFeat;
    if (!feat.eligible) {
      return l.levelUpControllerNotEligible(
        feat.name,
        feat.reason ?? l.levelUpControllerRequirementsFallback,
      );
    }
    final increase = feat.abilityIncrease;
    if (increase != null) {
      final ability = selection.featAbility ?? (increase.needsPick ? null : increase.options.first);
      if (ability == null) return l.levelUpControllerChooseAbility(feat.name);
      if (naturalScore(ability) + increase.amount > maxScore(ability)) {
        return l.levelUpControllerCannotRaise(
          feat.name,
          abilityLabel(l, ability),
          maxScore(ability),
        );
      }
    }
    final remove = feat.removeSavingThrows;
    if (remove != null && remove.asks && selection.removedSavingThrows.length != remove.choose) {
      return l.levelUpControllerChooseSaves(remove.choose, feat.name);
    }
    return null;
  }

  String? validate(int step) {
    final all = steps;
    if (step < 0 || step >= all.length) return null;
    final l = deviceDnd5eL10n();
    final target = all[step];
    switch (target.kind) {
      case LevelUpStepKind.classChoice:
        if (!planIsCurrent) return loadError ?? l.levelUpControllerLoadingPlan;
        final selected = plan!.selectedClass;
        if (selected != null && !selected.allowed) {
          return selected.reason ?? l.levelUpControllerCannotLevelClass;
        }
        return null;
      case LevelUpStepKind.hitPoints:
        return hitPointsRolled == null ? l.levelUpControllerEnterDie(hitDie) : null;
      case LevelUpStepKind.choice:
        final choice = choiceOf(target.choiceKey!);
        return choice == null ? null : validateChoice(choice);
      case LevelUpStepKind.review:
        for (var i = 0; i < all.length - 1; i++) {
          final error = validate(i);
          if (error != null) return error;
        }
        return null;
    }
  }

  bool get canConfirm => !submitting && validate(steps.length - 1) == null;
}
