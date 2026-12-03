import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';

import '../dnd5e_characters_repository.dart';
import '../domain/device_l10n.dart';
import '../domain/hp_mode_patch.dart';
import '../models.dart';
import 'level_up/level_grant_seen.dart';
import 'level_up/level_up_draft_actions.dart';
import 'level_up/level_up_request.dart';
import 'level_up/level_up_selection_actions.dart';
import 'level_up/level_up_state.dart';
import 'level_up/level_up_state_rules.dart';
import 'level_up/level_up_validation.dart';

export 'level_up/level_up_draft.dart';
export 'level_up/level_up_request.dart';
export 'level_up/level_up_selection.dart';
export 'level_up/level_up_selection_actions.dart';
export 'level_up/level_up_state.dart';
export 'level_up/level_up_state_rules.dart';
export 'level_up/level_up_validation.dart';

class HpModePendingException implements Exception {}

String describeLevelUpError(Object error) =>
    (error is HpModePendingException ? deviceDnd5eL10n().levelUpHpModePending : null) ??
    problemMessage(error) ??
    describeCharacterError(
      error,
      byStatus: {409: deviceDnd5eL10n().levelUpControllerNoGrantedLevel},
    );

class LevelUpController extends Notifier<LevelUpState>
    with LevelUpSelectionActions, LevelUpDraftActions {
  LevelUpController(this.characterId);

  @override
  final String characterId;

  int _request = 0;

  CharactersRepository get _repository => ref.read(charactersRepositoryProvider);

  Dnd5eCharactersRepository get _dnd5e => ref.read(dnd5eCharactersRepositoryProvider);

  @override
  LevelUpState build() {
    watchDraft();
    Future.microtask(() => _loadPlan(null));
    Future.microtask(_loadCharacter);
    return const LevelUpState();
  }

  Future<void> _loadCharacter() async {
    try {
      final character = await _repository.get(characterId);
      if (!ref.mounted) return;
      state = state.copyWith(character: character);
      acknowledgeLevelGrant(ref, character);
      final modes = (await _dnd5e.campaignRules(character.campaignId)).allowedHitPointModes;
      if (!ref.mounted || modes.isEmpty) return;
      final wanted = draftHpMode(character);
      final current = modes.any((m) => m.mode == wanted)
          ? wanted
          : modes.any((m) => m.mode == character.hpMode)
          ? character.hpMode
          : null;
      state = state.copyWith(hitPointModes: modes, hpMode: current ?? modes.first.mode);
    } catch (_) {}
  }

  void setHpMode(HpMode mode) => state = state.copyWith(hpMode: mode);

  Future<void> _applyHpMode() async {
    final mode = state.hpMode;
    final character = state.character;
    if (mode == null || character == null || character.hpMode == mode) return;
    final saved = await _dnd5e.patchSheet(characterId, hpModePatch(character, mode));
    if (saved is PendingApproval) throw HpModePendingException();
    if (saved is Saved) state = state.copyWith(character: saved.detail);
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
      final other = restoreDraft(plan);
      if (other != null) await selectClass(other);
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
      await _applyHpMode();
      final detail = await _dnd5e.applyLevelUp(characterId, state.request);
      if (!ref.mounted) return true;
      state = state.copyWith(submitting: false, completed: detail);
      clearDraft();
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
