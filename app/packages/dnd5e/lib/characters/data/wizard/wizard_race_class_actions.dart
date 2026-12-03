import 'dart:async';

import '../../domain/device_l10n.dart';
import 'wizard_controller_base.dart';
import 'wizard_enums.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_languages.dart';

mixin WizardRaceClassActions on WizardControllerBase {
  Future<void> selectRace(String index) async {
    if (state.raceIndex == index && state.race != null) return;
    state = state.copyWith(
      raceIndex: index,
      subraceIndex: null,
      race: null,
      loadError: null,
      originPlan: null,
      originAnswers: const {},
    );
    try {
      final detail = await catalog.raceDetail(index);
      if (!ref.mounted || state.raceIndex != index) return;
      state = state.copyWith(race: detail, loadError: null);
      state = state.copyWith(languages: state.trimmedLanguages);
    } catch (_) {
      if (!ref.mounted || state.raceIndex != index) return;
      state = state.copyWith(loadError: deviceDnd5eL10n().wizardControllerRaceLoadFailed);
    }
  }

  void selectSubrace(String? index) {
    state = state.copyWith(subraceIndex: index, originPlan: null, originAnswers: const {});
    state = state.copyWith(languages: state.trimmedLanguages);
    pruneAnswers();
  }

  void setApplyRacialBonuses(bool value) => state = state.copyWith(applyRacialBonuses: value);

  void setHeightText(String text) => state = state.copyWith(heightText: text);

  void setWeightText(String text) => state = state.copyWith(weightText: text);

  Future<void> selectClass(String index) async {
    if (state.classIndex == index && state.classDetail != null) return;
    state = state.copyWith(
      classIndex: index,
      subclassIndex: null,
      classDetail: null,
      skills: const {},
      cantrips: const [],
      leveledSpells: const [],
      preparedSpells: const {},
      equipmentMode: EquipmentMode.kit,
      equipmentOptions: const {},
      categoryPicks: const {},
      goldRoll: null,
      loadError: null,
    );
    try {
      final detail = await catalog.classDetail(index);
      if (!ref.mounted || state.classIndex != index) return;
      state = state.copyWith(classDetail: detail, loadError: null);
      pruneAnswers();
    } catch (_) {
      if (!ref.mounted || state.classIndex != index) return;
      state = state.copyWith(loadError: deviceDnd5eL10n().wizardControllerClassLoadFailed);
    }
  }

  void selectSubclass(String? index) => state = state.copyWith(subclassIndex: index);
}
