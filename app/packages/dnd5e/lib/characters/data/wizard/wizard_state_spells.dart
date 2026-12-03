import 'dart:math' as math;

import '../../../catalog/data/models.dart' show ClassLevel;
import '../../domain/character_format.dart';
import 'wizard_state.dart';
import 'wizard_state_scores.dart';

extension WizardStateSpells on WizardState {
  ClassLevel? get _levelOne => classDetail?.levels.where((l) => l.level == 1).firstOrNull;

  bool get needsSubclass {
    final detail = classDetail;
    return detail != null && detail.subclassLevel == 1 && detail.subclasses.isNotEmpty;
  }

  bool get _castsAtLevelOne {
    final level = _levelOne;
    final detail = classDetail;
    if (level == null || detail == null || !detail.isSpellcaster) return false;
    return (level.cantripsKnown ?? 0) > 0 ||
        (level.spellsKnown ?? 0) > 0 ||
        level.spellSlots.any((s) => s > 0) ||
        (detail.spellcasting?.maxSpellLevel[1] ?? 0) > 0;
  }

  int get maxCantrips => _castsAtLevelOne ? _levelOne?.cantripsKnown ?? 0 : 0;

  int get maxPrepared {
    final prepared = classDetail?.preparedAtLevelOne;
    if (!_castsAtLevelOne || prepared == null) return 0;
    var total = prepared.base;
    for (final ability in prepared.abilities) {
      final score = finalScore(abilityKeyOf(ability));
      total += score == null ? 0 : ((score - 10) / 2).floor();
    }
    return math.max(1, total);
  }

  int get maxSpells {
    if (!_castsAtLevelOne) return 0;
    final book = classDetail?.spellbookStartingSpells;
    if (book != null) return book;
    return _levelOne?.spellsKnown ?? maxPrepared;
  }

  bool get hasSpellStep => maxCantrips > 0 || maxSpells > 0;

  bool get hasSpellbook => hasSpellStep && classDetail?.spellbookStartingSpells != null;

  Set<String> get preparedChosen => {
    for (final s in leveledSpells)
      if (preparedSpells.contains(s.spellIndex)) s.spellIndex,
  };
}
