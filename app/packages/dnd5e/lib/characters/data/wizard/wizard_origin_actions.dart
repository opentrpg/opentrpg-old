import 'dart:async';

import 'package:opentrpg_core/core/network/api_error.dart';

import '../../models.dart';
import 'wizard_controller_base.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_equipment.dart';
import 'wizard_state_origin.dart';
import 'wizard_state_origin_errors.dart';
import 'wizard_state_patch.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

mixin WizardOriginActions on WizardControllerBase {
  @override
  Future<String> ensureDraft() async {
    final s = state;
    var id = createdId;
    if (id == null) {
      final created = await characters.create(
        campaignId,
        name: s.name.trim(),
        owner: await ownerToSend(s),
        system: s.creationSystem,
      );
      id = created.id;
      createdId = id;
    }
    await dnd5e.patchSheet(
      id,
      SheetPatch(
        name: s.name.trim(),
        raceIndex: s.raceIndex,
        subraceIndex: s.subraceIndex,
        backgroundIndex: s.backgroundIndex,
        applyRacialBonuses: s.applyRacialBonuses,
        baseAbilities: {for (final k in abilityKeys) k: s.abilities[k] ?? 10},
        classes: s.classIndex == null
            ? null
            : [
                SheetPatchClass(
                  classIndex: s.classIndex!,
                  subclassIndex: s.subclassIndex,
                  level: 1,
                ),
              ],
        proficiencies: s.classDetail == null ? null : s.sheetProficiencies,
        clear: {
          if (s.subraceIndex == null) 'subraceIndex',
          if (s.backgroundIndex == null) 'backgroundIndex',
        },
      ),
    );
    return id;
  }

  @override
  Future<void> loadOrigin() async {
    final request = ++originRequest;
    state = state.copyWith(originLoading: true, originError: null);
    try {
      final id = await ensureDraft();
      final plan = await dnd5e.originChoices(id);
      if (!ref.mounted || request != originRequest) return;
      final answers = <String, OriginAnswer>{};
      for (final c in plan.choices) {
        final typed = state.originAnswers[c.key];
        answers[c.key] =
            typed ??
            OriginAnswer(
              picks: [for (final i in c.selected) i.index],
              feat: c.feat?.index,
              ability: c.ability,
              removedSavingThrows: c.removedSavingThrows,
            );
      }
      state = state.copyWith(
        originPlan: plan,
        originAnswers: answers,
        originLoading: false,
        originError: null,
      );
      pruneAnswers();
    } catch (error) {
      if (!ref.mounted || request != originRequest) return;
      state = state.copyWith(
        originLoading: false,
        originError: problemMessage(error) ?? describeCharacterError(error),
      );
    }
  }

  void setAnswer(OriginChoice choice, OriginAnswer Function(OriginAnswer) change) {
    state = state.copyWith(
      originAnswers: {...state.originAnswers, choice.key: change(state.originAnswerOf(choice))},
    );
    pruneAnswers();
  }

  @override
  void pruneAnswers() {
    final s = state;
    final answers = s.prunedOriginAnswers;
    final picks = s.prunedCategoryPicks;
    if (_sameEntries(answers, s.originAnswers) && _sameEntries(picks, s.categoryPicks)) return;
    state = s.copyWith(originAnswers: answers, categoryPicks: picks);
  }

  static bool _sameEntries<T>(Map<String, T> a, Map<String, T> b) =>
      a.length == b.length && a.entries.every((e) => identical(e.value, b[e.key]));

  void toggleOriginOption(OriginChoice choice, String index) {
    final option = choice.option(index);
    if (option != null && !state.isOriginOptionVisibleIn(choice, option)) return;
    setAnswer(choice, (a) {
      final picks = [...a.picks];
      if (picks.remove(index)) return a.copyWith(picks: picks);
      if (option != null && !option.eligible) return a;
      if (picks.length < choice.choose) return a.copyWith(picks: [...picks, index]);
      if (choice.choose == 1) return a.copyWith(picks: [index]);
      return a;
    });
  }

  void setOriginText(OriginChoice choice, int slot, String text) {
    setAnswer(choice, (a) {
      final values = [...a.picks];
      while (values.length <= slot) {
        values.add('');
      }
      values[slot] = text;
      return a.copyWith(picks: values);
    });
  }

  void selectOriginFeat(OriginChoice choice, String index) {
    final option = choice.option(index);
    if (option == null || !option.eligible) return;
    setAnswer(
      choice,
      (a) => a.feat == index
          ? a.copyWith(feat: null, ability: null, removedSavingThrows: const [])
          : a.copyWith(feat: index, ability: null, removedSavingThrows: const []),
    );
    if (choice.key == starterFeatChoiceKey) trimSkills();
  }

  void trimSkills() {
    final choose = state.classSkillsToChoose;
    if (state.classDetail == null || state.skills.length <= choose) return;
    state = state.copyWith(skills: state.skills.take(choose).toSet());
  }

  void toggleOriginRemovedSave(OriginChoice choice, String ability) {
    setAnswer(choice, (a) {
      final feat = a.feat == null ? null : choice.option(a.feat!);
      final remove = feat?.removeSavingThrows;
      if (remove == null) return a;
      final saves = [...a.removedSavingThrows];
      if (saves.remove(ability)) return a.copyWith(removedSavingThrows: saves);
      if (saves.length < remove.choose) return a.copyWith(removedSavingThrows: [...saves, ability]);
      if (remove.choose == 1) return a.copyWith(removedSavingThrows: [ability]);
      return a;
    });
  }

  void setOriginFeatAbility(OriginChoice choice, String ability) =>
      setAnswer(choice, (a) => a.copyWith(ability: ability));

  @override
  Future<void> saveOrigin() async {
    final id = createdId ?? await ensureDraft();
    final answers = state.toOriginAnswers();
    final result = await dnd5e.saveOriginChoices(id, answers);
    if (ref.mounted) state = state.copyWith(originPlan: result);
  }
}
