import 'package:material_ui/material_ui.dart';

import '../encounter_models.dart';
import 'combatant_row.dart';

export 'combatant_row.dart';

class InitiativeList extends StatelessWidget {
  const InitiativeList({
    super.key,
    required this.encounter,
    required this.combatants,
    required this.selected,
    required this.onSelect,
    required this.onEditInitiative,
    this.onContextMenu,
  });

  final Encounter encounter;

  final List<Combatant> combatants;
  final Set<String> selected;
  final void Function(Combatant combatant, SelectMode mode) onSelect;
  final ValueChanged<Combatant> onEditInitiative;

  final void Function(Combatant combatant, Offset position)? onContextMenu;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const Key('initiative-list'),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
      itemCount: combatants.length,
      itemBuilder: (context, i) {
        final c = combatants[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: CombatantRow(
            combatant: c,
            active: c.id == encounter.activeCombatantId,
            selected: selected.contains(c.id),
            onSelect: (mode) => onSelect(c, mode),
            onEditInitiative: () => onEditInitiative(c),
            onContextMenu: onContextMenu == null ? null : (p) => onContextMenu!(c, p),
          ),
        );
      },
    );
  }
}
