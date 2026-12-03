import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models.dart';
import 'level_up_draft.dart';
import 'level_up_state.dart';
import 'level_up_state_rules.dart';

mixin LevelUpDraftActions on Notifier<LevelUpState> {
  String get characterId;

  LevelUpDraft? _pending;
  bool _checked = false;
  bool _switched = false;

  LevelUpDraftStore get _store => ref.read(levelUpDraftProvider(characterId).notifier);

  void watchDraft() => listenSelf((_, next) => _persist(next));

  void _persist(LevelUpState next) {
    final plan = next.plan;
    if (!_checked || _pending != null || plan == null) return;
    if (!next.planIsCurrent || next.completed != null) return;
    final steps = next.steps;
    final index = next.step.clamp(0, steps.length - 1);
    _store.save(
      LevelUpDraft(
        targetLevel: plan.targetLevel,
        classIndex: next.selectedClassIndex,
        stepId: steps[index].id,
        stepNumber: index + 1,
        stepCount: steps.length,
        hitPointsText: next.hitPointsText,
        hpMode: next.hpMode,
        selections: next.selections,
      ),
    );
  }

  String? restoreDraft(LevelUpPlan plan) {
    if (!_checked) {
      _checked = true;
      final draft = ref.read(levelUpDraftProvider(characterId));
      if (draft != null && draft.targetLevel != plan.targetLevel) {
        _store.clear();
      } else {
        _pending = draft;
      }
    }
    final draft = _pending;
    if (draft == null) {
      _persist(state);
      return null;
    }
    final other = draft.classIndex;
    if (other != null && other != plan.classIndex && !_switched) {
      _switched = true;
      return other;
    }
    _pending = null;
    if (other == null || other == plan.classIndex) {
      state = state.copyWith(selections: draft.selections, hitPointsText: draft.hitPointsText);
      final index = state.steps.indexWhere((s) => s.id == draft.stepId);
      if (index > 0) state = state.copyWith(step: index);
    }
    _persist(state);
    return null;
  }

  HpMode? draftHpMode(CharacterDetail character) {
    final draft = ref.read(levelUpDraftProvider(characterId));
    final target = character.pendingLevelUpTo ?? character.totalLevel + 1;
    return draft?.targetLevel == target ? draft?.hpMode : null;
  }

  void clearDraft() => _store.clear();
}
