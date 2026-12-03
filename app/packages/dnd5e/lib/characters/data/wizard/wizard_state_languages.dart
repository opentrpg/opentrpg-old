import 'dart:math' as math;

import '../../../catalog/data/models.dart' show LanguagePick, Trinket;
import '../../domain/device_l10n.dart';
import 'wizard_state.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

extension WizardStateLanguages on WizardState {
  Set<String> get fixedLanguages => {...?race?.languages, ...?subrace?.languages};

  Set<String> get allLanguages => {...fixedLanguages, ...languages};

  List<LanguageSlot> get languageSlots => [
    for (final (key, pick) in <(String, LanguagePick?)>[
      ('race.languages', race?.choices.languages),
      ('race.subrace.languages', subrace?.choices.languages),
      ('background.languages', background?.choices.languages),
    ])
      if (pick != null && pick.choose > 0) (key: key, choose: pick.choose, from: pick.from),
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
      !languages.contains(language) &&
      languages.length < languagesToChoose &&
      distributeLanguages([...languages, language]) != null;

  Set<String> get trimmedLanguages {
    final fixed = fixedLanguages;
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
