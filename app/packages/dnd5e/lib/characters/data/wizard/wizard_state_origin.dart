import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'wizard_state.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

extension WizardStateOrigin on WizardState {
  bool get originAsks =>
      (race?.choices.asksBesidesLanguages ?? false) ||
      (subrace?.choices.asksBesidesLanguages ?? false) ||
      (background?.choices.asksBesidesLanguages ?? false) ||
      (originPlan?.choices.any((c) => c.isInstead && c.required > 0) ?? false);

  bool get classAsks => classDetail?.hasLevelOneChoices ?? false;

  bool get needsOriginStep => originAsks || classAsks;

  String originStepLabelOf(Dnd5eLocalizations l) => switch ((originAsks, classAsks)) {
    (true, true) => l.wizardControllerOriginStepLabelBoth,
    (false, true) => l.wizardControllerOriginStepLabelClass,
    _ => l.wizardControllerOriginStepLabelRace,
  };

  String originStepTitleOf(Dnd5eLocalizations l) => switch ((originAsks, classAsks)) {
    (true, true) => l.wizardControllerOriginStepTitleBoth,
    (false, true) => l.wizardControllerOriginStepTitleClass,
    _ => l.wizardControllerOriginStepTitleRace,
  };

  String originStepSubtitleOf(Dnd5eLocalizations l) => switch ((originAsks, classAsks)) {
    (true, true) => l.wizardControllerOriginStepSubtitleBoth,
    (false, true) => l.wizardControllerOriginStepSubtitleClass,
    _ => l.wizardControllerOriginStepSubtitleRace,
  };

  List<OriginChoice> get originChoices => [
    for (final c in originPlan?.choices ?? const <OriginChoice>[])
      if (c.kind != OriginChoiceKind.language || c.isClassChoice || c.isInstead) c,
  ];

  List<OriginChoice> get raceAndBackgroundChoices => [
    for (final c in originChoices)
      if (c.key != starterFeatChoiceKey) c,
  ];

  List<OriginChoice> get visibleOriginChoices => [
    for (final c in raceAndBackgroundChoices)
      if (originRequirementMet(c.requires)) c,
  ];

  bool originRequirementMet(({String choiceKey, String index})? requires) =>
      requires == null ||
      (originAnswers[requires.choiceKey]?.picks.contains(requires.index) ?? false) ||
      originAnswers[requires.choiceKey]?.feat == requires.index;

  OriginChoice? get starterFeatChoice {
    for (final c in originChoices) {
      if (c.key == starterFeatChoiceKey) return c;
    }
    return null;
  }

  OriginAnswer originAnswerOf(OriginChoice choice) =>
      originAnswers[choice.key] ?? const OriginAnswer();

  bool isOriginOptionVisible(LevelUpOption option) => originRequirementMet(option.requires);

  Map<String, OriginAnswer> get prunedOriginAnswers {
    final plan = originPlan;
    if (plan == null) return originAnswers;
    final pruned = <String, OriginAnswer>{};
    for (final choice in plan.choices) {
      final answer = originAnswers[choice.key];
      if (answer == null) continue;
      if (!originRequirementMet(choice.requires)) continue;
      var kept = answer;
      if (choice.kind == OriginChoiceKind.feat) {
        final feat = answer.feat == null ? null : choice.option(answer.feat!);
        if (answer.feat != null && (feat == null || !isOriginOptionVisible(feat))) {
          kept = kept.copyWith(feat: null, ability: null, removedSavingThrows: const []);
        }
      } else if (!choice.freeText) {
        final picks = [
          for (final p in answer.picks)
            if (choice.option(p) case final option? when isOriginOptionVisible(option)) p,
        ];
        if (picks.length != answer.picks.length) kept = kept.copyWith(picks: picks);
      }
      pruned[choice.key] = kept;
    }
    return pruned;
  }

  Set<String> get toolProficiencyIndexes {
    final answers = prunedOriginAnswers;
    return {
      ...?classDetail?.toolProficiencies,
      ...?race?.choices.fixedTools,
      ...?subrace?.choices.fixedTools,
      ...?background?.choices.fixedTools,
      for (final c in originPlan?.choices ?? const <OriginChoice>[])
        if (c.kind == OriginChoiceKind.tool && !c.freeText) ...?answers[c.key]?.picks,
    };
  }
}
