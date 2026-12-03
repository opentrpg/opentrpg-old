import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';

import '../dnd5e_characters_repository.dart';
import '../domain/device_l10n.dart';
import 'level_up/level_up_request.dart';
import 'level_up/level_up_selection_actions.dart';
import 'level_up/level_up_state.dart';
import 'level_up/level_up_state_rules.dart';
import 'level_up/level_up_validation.dart';

export 'level_up/level_up_request.dart';
export 'level_up/level_up_selection.dart';
export 'level_up/level_up_selection_actions.dart';
export 'level_up/level_up_state.dart';
export 'level_up/level_up_state_rules.dart';
export 'level_up/level_up_validation.dart';

String describeLevelUpError(Object error) =>
    problemMessage(error) ??
    describeCharacterError(
      error,
      byStatus: {409: deviceDnd5eL10n().levelUpControllerNoGrantedLevel},
    );

class LevelUpController extends Notifier<LevelUpState> with LevelUpSelectionActions {
  LevelUpController(this.characterId);

  final String characterId;

  int _request = 0;

  CharactersRepository get _repository => ref.read(charactersRepositoryProvider);

  Dnd5eCharactersRepository get _dnd5e => ref.read(dnd5eCharactersRepositoryProvider);

  @override
  LevelUpState build() {
    Future.microtask(() => _loadPlan(null));
    Future.microtask(_loadCharacter);
    return const LevelUpState();
  }

  Future<void> _loadCharacter() async {
    try {
      final character = await _repository.get(characterId);
      if (ref.mounted) state = state.copyWith(character: character);
    } catch (_) {}
  }

  Future<void> _loadPlan(String? classIndex) async {
    final request = ++_request;
    state = state.copyWith(loading: true, loadError: null);
    try {
      final plan = await _dnd5e.levelUpPlan(characterId, classIndex: classIndex);
      if (!ref.mounted || request != _request) return;
      state = state.copyWith(
        plan: plan,
        classIndex: plan.classIndex,
        loading: false,
        selections: const {},
        submitError: null,
      );
    } catch (error) {
      if (!ref.mounted || request != _request) return;
      state = state.copyWith(loading: false, loadError: describeLevelUpError(error));
    }
  }

  Future<void> reload() => _loadPlan(state.classIndex);

  Future<void> selectClass(String classIndex) async {
    if (classIndex == state.selectedClassIndex && state.planIsCurrent) return;
    state = state.copyWith(classIndex: classIndex, selections: const {});
    await _loadPlan(classIndex);
  }

  void goTo(int step) {
    final last = state.steps.length - 1;
    state = state.copyWith(step: step.clamp(0, last), submitError: null);
  }

  void back() => goTo(state.step - 1);

  String? next() {
    final error = state.validate(state.step);
    if (error != null) return error;
    goTo(state.step + 1);
    return null;
  }

  String? validate(int step) => state.validate(step);

  bool get canConfirm => state.canConfirm;

  void setHitPoints(String text) => state = state.copyWith(hitPointsText: text);

  Future<bool> submit() async {
    if (!state.canConfirm) return false;
    state = state.copyWith(submitting: true, submitError: null);
    try {
      final detail = await _dnd5e.applyLevelUp(characterId, state.request);
      if (!ref.mounted) return true;
      state = state.copyWith(submitting: false, completed: detail);
      ref.invalidate(characterControllerProvider(characterId));
      ref.invalidate(campaignCharactersControllerProvider(detail.campaignId));
      return true;
    } catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(submitting: false, submitError: describeLevelUpError(error));
      return false;
    }
  }
}

final levelUpControllerProvider = NotifierProvider.autoDispose
    .family<LevelUpController, LevelUpState, String>(LevelUpController.new);
