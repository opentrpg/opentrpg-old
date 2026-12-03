import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/models.dart' show SpellDetail;
import '../../dnd5e_characters_controller.dart';
import '../../domain/spell_combat.dart';
import '../../models.dart';

typedef CombatSpellEntry = ({CharacterSpell spell, SpellDetail detail});

List<CombatSpellEntry>? combatSpellsOf(
  WidgetRef ref,
  CharacterDetail c, {
  required bool castableOnly,
}) {
  if (c.spells.isEmpty) return const [];
  final info = ref.watch(spellInfoProvider(spellInfoKey(c.spells.map((s) => s.spellIndex)))).value;
  if (info == null) return null;
  final seen = <String>{};
  final castable = <CombatSpellEntry>[
    for (final s in c.spells)
      if (info[s.spellIndex] case final SpellDetail detail
          when isCastable(c, s, s.level ?? detail.level) && seen.add(s.spellIndex))
        (spell: s, detail: detail),
  ];
  final spells = [
    ...castable,
    if (!castableOnly)
      for (final s in c.spells)
        if (info[s.spellIndex] case final SpellDetail detail when seen.add(s.spellIndex))
          (spell: s, detail: detail),
  ];
  return spells..sort((a, b) {
    final byLevel = a.detail.level.compareTo(b.detail.level);
    return byLevel != 0 ? byLevel : a.detail.name.compareTo(b.detail.name);
  });
}
