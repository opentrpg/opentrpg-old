import 'dart:math' as math;

import '../../../catalog/data/models.dart' show GrantGroupSpec, Trinket;
import '../../domain/device_l10n.dart';
import 'wizard_state.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

extension WizardStateLanguages on WizardState {
  Set<String> get fixedLanguages => {...?race?.languages, ...?subrace?.languages};

  Set<String> get grantedLanguages => {
    ...?race?.choices.fixedLanguages,
    ...?subrace?.choices.fixedLanguages,
    ...?background?.choices.fixedLanguages,
  };

  Set<String> get allLanguages => {...fixedLanguages, ...grantedLanguages, ...languages};

  List<LanguageSlot> get languageSlots => [
    for (final (prefix, groups) in <(String, List<GrantGroupSpec>?)>[
      ('race.', race?.choices.languages),
      ('race.subrace.', subrace?.choices.languages),
      ('background.', background?.choices.languages),
    ])
      for (final g in groups ?? const <GrantGroupSpec>[])
        if (g.choose > 0) (key: '${prefix}languages.${g.key}', choose: g.choose, from: g.from),
  ];

  int get languagesToChoose => languageSlots.fold(0, (n, s) => n + s.choose);

  int get languagesRemaining => math.max(0, languagesToChoose - languages.length);

  Map<String, List<String>>? distributeLanguages(List<String> picks) {
    final slots = languageSlots;
    final assigned = [for (final _ in slots) <String>[]];
    bool place(int i) {
      if (i == picks.length) return true;
      for (var k = 0; k < slots.length; k++) {
        final slot = slots[k];
        if (assigned[k].length >= slot.choose) continue;
        if (slot.from.isNotEmpty && !slot.from.contains(picks[i])) continue;
        assigned[k].add(picks[i]);
        if (place(i + 1)) return true;
        assigned[k].removeLast();
      }
      return false;
    }

    if (!place(0)) return null;
    return {for (var k = 0; k < slots.length; k++) slots[k].key: assigned[k]};
  }

  bool canPickLanguage(String language) =>
      !fixedLanguages.contains(language) &&
      !grantedLanguages.contains(language) &&
      !languages.contains(language) &&
      languages.length < languagesToChoose &&
      distributeLanguages([...languages, language]) != null;

  Set<String> get trimmedLanguages {
    final fixed = {...fixedLanguages, ...grantedLanguages};
    final kept = <String>[];
    for (final l in languages) {
      if (fixed.contains(l)) continue;
      if (distributeLanguages([...kept, l]) != null) kept.add(l);
    }
    return kept.toSet();
  }

  bool get _trinketRollValid =>
      trinketRoll != null && trinketRoll! >= trinketRollMin && trinketRoll! <= trinketRollMax;

  Trinket? get trinket =>
      _trinketRollValid ? trinketTable?.where((t) => t.roll == trinketRoll).firstOrNull : null;

  bool get trinketNeedsText => _trinketRollValid && trinketTable != null && trinket == null;

  String? get trinketDescription {
    final text = trinketText.trim();
    return trinketNeedsText && text.isNotEmpty ? text : null;
  }

  String? get trinketError => trinketRoll != null && !_trinketRollValid
      ? deviceDnd5eL10n().wizardControllerTrinketRange(trinketRollMin, trinketRollMax)
      : null;
}
