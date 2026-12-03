import 'dart:math' as math;

import '../../../catalog/data/models.dart' show ClassLevel;
import '../../domain/character_format.dart';
import 'wizard_state.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

extension WizardStateSpells on WizardState {
  ClassLevel? get _levelOne => classDetail?.levels.where((l) => l.level == 1).firstOrNull;

  bool get needsSubclass {
    final detail = classDetail;
    final index = classIndex;
    return detail != null &&
        index != null &&
        subclassUnlockLevel(index) <= 1 &&
        detail.subclasses.isNotEmpty;
  }

  int get maxCantrips => _levelOne?.cantripsKnown ?? 0;

  bool get hasSpellStep {
    final level = _levelOne;
    final detail = classDetail;
    if (level == null || detail == null) return false;
    final casts =
        (level.cantripsKnown ?? 0) > 0 ||
        (level.spellsKnown ?? 0) > 0 ||
        level.spellSlots.any((s) => s > 0);
    return detail.isSpellcaster && casts;
  }

  bool get hasSpellbook => hasSpellStep && classDetail?.index == wizardClassIndex;

  int get maxPrepared {
    final detail = classDetail;
    if (!hasSpellStep || detail == null || !wizardPreparingClasses.contains(detail.index)) return 0;
    final ability = detail.spellcastingAbility;
    final score = ability == null ? null : finalScore(abilityKeyOf(ability));
    final modifier = score == null ? 0 : ((score - 10) / 2).floor();
    return math.max(1, modifier + 1);
  }

  int get maxSpells {
    final level = _levelOne;
    final detail = classDetail;
    if (!hasSpellStep || level == null || detail == null) return 0;
    if (hasSpellbook) return wizardSpellbookSize;
    if (level.spellsKnown != null) return level.spellsKnown!;
    return maxPrepared;
  }

  Set<String> get preparedChosen => {
    for (final s in leveledSpells)
      if (preparedSpells.contains(s.spellIndex)) s.spellIndex,
  };
}
