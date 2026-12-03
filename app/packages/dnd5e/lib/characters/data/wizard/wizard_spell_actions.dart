import '../../models.dart';
import 'wizard_controller_base.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_spells.dart';

mixin WizardSpellActions on WizardControllerBase {
  void addSpells(List<CharacterSpell> spells) {
    final cantrips = [...state.cantrips];
    final leveled = [...state.leveledSpells];
    final prepared = {...state.preparedChosen};
    for (final s in spells) {
      final exists = [...cantrips, ...leveled].any((e) => e.spellIndex == s.spellIndex);
      if (exists) continue;
      if ((s.level ?? 1) == 0) {
        cantrips.add(s);
      } else {
        leveled.add(s);
        if (state.hasSpellbook && prepared.length < state.maxPrepared) prepared.add(s.spellIndex);
      }
    }
    state = state.copyWith(cantrips: cantrips, leveledSpells: leveled, preparedSpells: prepared);
  }

  bool togglePrepared(String spellIndex) {
    final prepared = {...state.preparedChosen};
    if (!prepared.remove(spellIndex)) {
      if (prepared.length >= state.maxPrepared) return false;
      prepared.add(spellIndex);
    }
    state = state.copyWith(preparedSpells: prepared);
    return true;
  }

  void removeSpell(String spellIndex) => state = state.copyWith(
    preparedSpells: {...state.preparedSpells}..remove(spellIndex),
    cantrips: [
      for (final s in state.cantrips)
        if (s.spellIndex != spellIndex) s,
    ],
    leveledSpells: [
      for (final s in state.leveledSpells)
        if (s.spellIndex != spellIndex) s,
    ],
  );
}
