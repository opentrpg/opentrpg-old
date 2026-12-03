import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models.dart';
import 'level_up_request.dart';
import 'level_up_selection.dart';
import 'level_up_state.dart';
import 'level_up_state_rules.dart';

mixin LevelUpSelectionActions on Notifier<LevelUpState> {
  void _update(String key, LevelUpSelection Function(LevelUpSelection) change) {
    state = state.copyWith(
      selections: {...state.selections, key: change(state.selectionOf(key))},
      submitError: null,
    );
    _prune();
  }

  void _prune() {
    final pruned = state.prunedSelections;
    if (!sameSelections(pruned, state.selections)) state = state.copyWith(selections: pruned);
  }

  static bool sameSelections(Map<String, LevelUpSelection> a, Map<String, LevelUpSelection> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final other = b[e.key];
      if (other == null) return false;
      if (!identical(other, e.value) &&
          (other.feat != e.value.feat || !sameList(other.selected, e.value.selected))) {
        return false;
      }
    }
    return true;
  }

  static bool sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void toggleOption(LevelUpChoice choice, String index) {
    final option = choice.option(index);
    _update(choice.key, (s) {
      final selected = [...s.selected];
      if (selected.remove(index)) return s.copyWith(selected: selected);
      if (option != null && (!option.eligible || !state.isAvailableIn(choice, option))) return s;
      final needed = state.neededPicks(choice);
      if (selected.length < needed) return s.copyWith(selected: [...selected, index]);
      if (needed == 1) return s.copyWith(selected: [index]);
      return s;
    });
  }

  void setText(LevelUpChoice choice, int slot, String text) {
    _update(choice.key, (s) {
      final values = [...s.selected];
      while (values.length <= slot) {
        values.add('');
      }
      values[slot] = text;
      return s.copyWith(selected: values);
    });
  }

  void setReplaced(LevelUpChoice choice, String? index) => _setReplaced(choice, [?index]);

  void toggleReplaced(LevelUpChoice choice, String index) {
    final current = state.selectionOf(choice.key).replaced;
    final count = choice.replace?.count ?? 1;
    _setReplaced(
      choice,
      current.contains(index)
          ? [...current.where((r) => r != index)]
          : count <= 1
          ? [index]
          : current.length >= count
          ? current
          : [...current, index],
    );
  }

  void _setReplaced(LevelUpChoice choice, List<String> replaced) {
    _update(choice.key, (s) {
      final next = s.copyWith(replaced: replaced);
      final needed = choice.required + replaced.length;
      if (choice.freeText || next.selected.length <= needed) return next;
      return next.copyWith(selected: next.selected.sublist(0, needed));
    });
  }

  void setImprovementMode(LevelUpChoice choice, ImprovementMode mode) =>
      _update(choice.key, (s) => s.copyWith(mode: mode));

  void adjustAsi(LevelUpChoice choice, String ability, int delta) {
    _update(choice.key, (s) {
      final current = s.asi[ability] ?? 0;
      final next = current + delta;
      if (next < 0 || next > improvementPoints) return s;
      if (delta > 0) {
        if (s.asiTotal + delta > improvementPoints) return s;
        if (state.naturalScore(ability) + next > state.maxScore(ability)) return s;
      }
      return s.copyWith(asi: {...s.asi, ability: next}, mode: ImprovementMode.asi);
    });
  }

  void selectFeat(LevelUpChoice choice, String index) {
    final option = choice.option(index);
    if (option == null || !option.eligible) return;
    _update(
      choice.key,
      (s) => s.copyWith(
        feat: s.feat == index ? null : index,
        featAbility: null,
        removedSavingThrows: const [],
        mode: ImprovementMode.feat,
      ),
    );
  }

  void setFeatAbility(LevelUpChoice choice, String ability) =>
      _update(choice.key, (s) => s.copyWith(featAbility: ability));

  void toggleRemovedSave(LevelUpChoice choice, String ability) => _update(choice.key, (s) {
    final feat = s.feat == null ? null : choice.option(s.feat!);
    final remove = feat?.removeSavingThrows;
    if (remove == null) return s;
    final current = [...s.removedSavingThrows];
    if (!current.remove(ability)) {
      if (current.length >= remove.choose) return s;
      current.add(ability);
    }
    return s.copyWith(removedSavingThrows: current);
  });
}
