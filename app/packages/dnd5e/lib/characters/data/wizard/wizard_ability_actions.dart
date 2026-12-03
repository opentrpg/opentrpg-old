import '../../domain/character_format.dart';
import 'wizard_controller_base.dart';
import 'wizard_enums.dart';
import 'wizard_state_copy.dart';

mixin WizardAbilityActions on WizardControllerBase {
  void setMethod(AbilityMethod method) => state = state.copyWith(method: method);

  bool changePointBuy(String key, int delta) {
    final scores = state.pointBuyScores;
    final current = scores[key] ?? pointBuyMin;
    final target = current + delta;
    if (target < pointBuyMin || target > pointBuyMax) return false;
    final updated = {...scores, key: target};
    if (pointBuyTotal(updated.values) > pointBuyBudget) return false;
    state = state.copyWith(pointBuyScores: updated);
    return true;
  }

  void setPointBuyScore(String key, int value) =>
      state = state.copyWith(pointBuyScores: {...state.pointBuyScores, key: value});

  void assignArray(String key, int? value) {
    final scores = {...state.arrayScores};
    if (value == null) {
      scores.remove(key);
    } else {
      scores.removeWhere((_, v) => v == value);
      scores[key] = value;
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

  void setManualScore(String key, int value) =>
      state = state.copyWith(manualScores: {...state.manualScores, key: value});
}
