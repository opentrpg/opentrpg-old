import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';

import '../../../catalog/data/models.dart' show Condition;
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';
import 'party_member_row.dart';

export 'party_hp_bar.dart';
export 'party_member_row.dart';

class PartyRoster extends StatelessWidget {
  const PartyRoster({
    super.key,
    required this.members,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
    this.conditions = const [],
    this.cardKey = const Key('party-roster'),
  });

  final List<PartyMember> members;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final ValueChanged<PartyMember> onOpen;
  final List<Condition> conditions;
  final Key cardKey;

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text(context.l5e.partyRosterEmpty, key: const Key('party-empty'))),
      );
    }
    final names = {for (final c in conditions) c.index: c.displayName};
    return StyledCard(
      key: cardKey,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, m) in members.indexed) ...[
            if (i > 0) const Divider(height: 1),
            PartyMemberRow(
              member: m,
              selected: selected.contains(m.id),
              conditionNames: names,
              onToggle: () => onToggle(m.id),
              onOpen: () => onOpen(m),
            ),
          ],
        ],
      ),
    );
  }
}
