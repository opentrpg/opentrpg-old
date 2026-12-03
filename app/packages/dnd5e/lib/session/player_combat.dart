import 'package:material_ui/material_ui.dart';

import '../characters/models.dart';
import '../characters/ui/combat/combat_view.dart';
import '../encounter/ui/own_initiative_card.dart';

class Dnd5ePlayerCombat extends StatelessWidget {
  const Dnd5ePlayerCombat({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) => CombatView(
    character: character,
    canEdit: true,
    inSession: true,
    scrollingHeader: OwnInitiativeCard(campaignId: character.campaignId, characterId: character.id),
  );
}
