import '../../models.dart';
import 'level_up_selection.dart';
import 'level_up_state.dart';

extension LevelUpStateRules on LevelUpState {
  String? get subclassIndex {
    final p = plan;
    if (p == null) return null;
    for (final choice in p.choices) {
      if (choice.kind == LevelChoiceKind.subclass && choice.subclassIndex == null) {
        final picked = selectionOf(choice.key).selected;
        if (picked.isNotEmpty) return picked.first;
      }
    }
    return p.selectedClass?.subclassIndex;
  }

  List<LevelUpChoice> get visibleChoices {
    final p = plan;
    if (p == null) return const [];
    final subclass = subclassIndex;
    return [
      for (final c in p.choices)
        if ((c.subclassIndex == null || c.subclassIndex == subclass) &&
            requirementMet(c.requires) &&
            !c.asksNothing)
          c,
    ];
  }

  bool requirementMet(({String choiceKey, String index})? requires) {
    if (requires == null) return true;
    final selection = selectionOf(requires.choiceKey);
    return selection.selected.contains(requires.index) || selection.feat == requires.index;
  }

  List<LevelUpFeature> get visibleFeatures {
    final p = plan;
    if (p == null) return const [];
    final subclass = subclassIndex;
    return [
      for (final f in p.automaticFeatures)
        if (f.subclassIndex == null || f.subclassIndex == subclass) f,
    ];
  }

  LevelUpChoice? choiceOf(String key) {
    for (final c in visibleChoices) {
      if (c.key == key) return c;
    }
    return null;
  }

  List<LevelUpStep> get steps => [
    LevelUpStep.classChoice,
    if (!hitPointsFixed) LevelUpStep.hitPoints,
    for (final c in visibleChoices) LevelUpStep.choice(c.key),
    LevelUpStep.review,
  ];

  bool get hitPointsFixed => hitPointModes.length == 1 && hpMode == HpMode.fixed;

  LevelUpStep get currentStep {
    final all = steps;
    return all[step.clamp(0, all.length - 1)];
  }

  int get hitDie => plan?.hitDie ?? 8;

  int? get hitPointsRolled {
    if (hpMode == HpMode.fixed) return fixedHitPoints(hitDie);
    final value = int.tryParse(hitPointsText.trim());
    if (value == null || value < 1 || value > hitDie) return null;
    return value;
  }

  int? get hitPointsGained {
    final rolled = hitPointsRolled;
    if (rolled == null) return null;
    final total = rolled + (plan?.conModifier ?? 0);
    return total < 1 ? 1 : total;
  }

  int maxScore(String ability) => character?.sheet.abilityMax(ability) ?? improvementMaxScore;

  int naturalScore(String ability) {
    final sheet = character?.sheet;
    if (sheet == null) return 10;
    final breakdown = sheet.breakdown('ability.$ability');
    if (breakdown != null && breakdown.parts.isNotEmpty) {
      return breakdown.parts
          .where((p) => p.source != 'item' && p.source != 'override')
          .fold(0, (sum, p) => sum + p.value);
    }
    return sheet.ability(ability).score;
  }

  bool isAvailable(LevelUpOption option) => requirementMet(option.requires);

  bool isAvailableIn(LevelUpChoice choice, LevelUpOption option) =>
      isAvailable(option) &&
      (choice.linkedTo?.isWithin != true || option.parent == linkedAnswer(choice));

  LevelUpChoice? linkedChoice(LevelUpChoice choice) {
    final key = choice.linkedTo?.choiceKey;
    for (final c in plan?.choices ?? const <LevelUpChoice>[]) {
      if (c.key == key) return c;
    }
    return null;
  }

  String? linkedAnswer(LevelUpChoice choice) {
    final link = choice.linkedTo;
    if (link == null) return null;
    final selection = selectionOf(link.choiceKey);
    final feat = selection.feat;
    if (feat == null) return selection.selected.isEmpty ? null : selection.selected.first;
    final increase = linkedChoice(choice)?.option(feat)?.abilityIncrease;
    if (selection.featAbility != null || increase == null) return selection.featAbility;
    return increase.needsPick ? null : increase.options.first;
  }

  List<LevelUpOption> availableOptions(LevelUpChoice choice) => [
    for (final o in choice.options)
      if (isAvailableIn(choice, o)) o,
  ];

  int neededPicks(LevelUpChoice choice) {
    var needed = choice.required;
    if (choice.linkedTo != null || choice.options.any((o) => o.requires != null)) {
      final available = choice.options.where((o) => o.eligible && isAvailableIn(choice, o)).length;
      if (available < needed) needed = available;
    }
    return needed + selectionOf(choice.key).replaced.length;
  }
}

int fixedHitPoints(int die) => die ~/ 2 + 1;
