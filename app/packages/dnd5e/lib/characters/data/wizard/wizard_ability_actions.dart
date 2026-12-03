import '../../../catalog/data/models.dart' show AbilityScoreMethod, AbilityScoreMethodKind;
import '../../models.dart' show abilityKeys;
import 'wizard_controller_base.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_scores.dart';

mixin WizardAbilityActions on WizardControllerBase {
  void setAbilityMethods(List<AbilityScoreMethod> methods) {
    state = state.copyWith(abilityMethods: methods);
    final first = methods.firstOrNull;
    if (first != null && state.abilityMethod == null) setMethod(first.index);
  }

  void setMethod(String index) {
    final method = state.abilityMethods.where((m) => m.index == index).firstOrNull;
    if (method == null) return;
    state = state.copyWith(
      methodIndex: index,
      pointBuyScores: method.kind == AbilityScoreMethodKind.pointBuy
          ? {for (final k in abilityKeys) k: method.min}
          : const {},
      arrayScores: const {},
      rollInputs: const ['', '', '', '', '', ''],
      rollAssignment: const {},
    );
  }

  bool changePointBuy(String key, int delta) {
    final method = state.abilityMethod;
    if (method == null) return false;
    final scores = state.pointBuyScores;
    final target = (scores[key] ?? method.min) + delta;
    if (target < method.min || target > method.max || !method.costs.containsKey(target)) {
      return false;
    }
    final updated = {...scores, key: target};
    if (method.totalCost(updated.values) > method.budget) return false;
    state = state.copyWith(pointBuyScores: updated);
    return true;
  }

  void assignArray(String key, int? slot) {
    final scores = {...state.arrayScores};
    if (slot == null) {
      scores.remove(key);
    } else {
      scores.removeWhere((_, v) => v == slot);
      scores[key] = slot;
    }
    state = state.copyWith(arrayScores: scores);
  }

  void setRollInput(int index, String text) {
    final inputs = [...state.rollInputs];
    inputs[index] = text;
    state = state.copyWith(rollInputs: inputs, rollAssignment: const {});
  }

  void assignRoll(String key, int? slot) {
    final scores = {...state.rollAssignment};
    if (slot == null) {
      scores.remove(key);
    } else {
      scores.removeWhere((_, v) => v == slot);
      scores[key] = slot;
    }
    state = state.copyWith(rollAssignment: scores);
  }

  void setManualScore(String key, int? value) {
    final scores = {...state.manualScores};
    if (value == null) {
      scores.remove(key);
    } else {
      scores[key] = value;
    }
    state = state.copyWith(manualScores: scores);
  }
}
