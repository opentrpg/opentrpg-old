import '../../models.dart';
import 'level_up_selection.dart';
import 'level_up_state.dart';
import 'level_up_state_rules.dart';
import 'level_up_validation.dart';

bool _hasOptionPicks(LevelUpChoice choice) =>
    choice.kind != LevelChoiceKind.asiOrFeat && !choice.freeText;

extension LevelUpRequestBuilder on LevelUpState {
  Map<String, LevelUpSelection> get prunedSelections {
    final visible = {for (final c in visibleChoices) c.key: c};
    final pruned = <String, LevelUpSelection>{};
    for (final e in selections.entries) {
      final choice = visible[e.key];
      if (choice == null) continue;
      var selection = e.value;
      if (_hasOptionPicks(choice)) {
        final kept = [
          for (final index in selection.selected)
            if (choice.option(index) case final option? when isAvailableIn(choice, option)) index,
        ];
        if (kept.length != selection.selected.length) {
          selection = selection.copyWith(selected: kept);
        }
      }
      if (selection.feat != null) {
        final feat = choice.option(selection.feat!);
        if (feat == null || !isAvailable(feat)) {
          selection = selection.copyWith(
            feat: null,
            featAbility: null,
            removedSavingThrows: const [],
          );
        }
      }
      pruned[e.key] = selection;
    }
    return pruned;
  }

  LevelUpRequest get request {
    final answers = <LevelUpChoiceAnswer>[];
    final selections = prunedSelections;
    for (final choice in visibleChoices) {
      if (choice.linkedTo?.isSame ?? false) continue;
      final selection = selections[choice.key] ?? const LevelUpSelection();
      if (choice.kind == LevelChoiceKind.asiOrFeat) {
        if (choice.required == 0 && validateChoice(choice) != null) continue;
        if (!featMode(choice, selection)) {
          answers.add(
            LevelUpChoiceAnswer.asi(choice.key, {
              for (final e in selection.asi.entries)
                if (e.value > 0) e.key: e.value,
            }),
          );
        } else if (selection.feat != null) {
          final feat = choice.option(selection.feat!);
          final increase = feat?.abilityIncrease;
          answers.add(
            LevelUpChoiceAnswer.feat(
              choice.key,
              selection.feat!,
              ability: increase == null
                  ? null
                  : selection.featAbility ?? (increase.needsPick ? null : increase.options.first),
              removedSavingThrows: feat?.removeSavingThrows?.asks ?? false
                  ? selection.removedSavingThrows
                  : const [],
            ),
          );
        }
        continue;
      }
      final picks = [
        for (final s in selection.selected)
          if (s.trim().isNotEmpty) choice.freeText ? s.trim() : s,
      ];
      if (picks.isEmpty && selection.replaced.isEmpty && choice.required == 0) continue;
      answers.add(LevelUpChoiceAnswer.picks(choice.key, picks, replaced: selection.replaced));
    }
    return LevelUpRequest(
      classIndex: plan?.classIndex,
      hitPointsRolled: hitPointsRolled ?? 0,
      choices: answers,
    );
  }
}
