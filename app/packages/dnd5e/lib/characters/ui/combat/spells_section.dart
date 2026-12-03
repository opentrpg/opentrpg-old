import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'spell_row.dart';
import 'spells_data.dart';
import 'wild_magic_surge.dart';

export 'spell_list_section.dart';
export 'spell_row.dart';
export 'spells_data.dart';

class SpellsSection extends ConsumerWidget {
  const SpellsSection({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final spells = combatSpellsOf(ref, c, castableOnly: true);
    if (spells == null || spells.isEmpty) return const SizedBox.shrink();
    final surgeTable = wildMagicSurgeTable(ref, c);
    return CombatGroup(
      key: const Key('combat-spells'),
      title: l.spellsTitle,
      children: [
        for (final s in spells)
          SpellRow(
            key: Key('combat-spell-${s.detail.index}'),
            character: c,
            spell: s.spell,
            detail: s.detail,
            canEdit: canEdit,
            surgeTable: surgeTable,
          ),
      ],
    );
  }
}
