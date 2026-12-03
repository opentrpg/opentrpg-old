import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'class_panels.dart';
import 'resources_section.dart';

enum CombatSection {
  actions,
  spells,
  resources,
  status,
  more;

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    actions => l.combatSectionActions,
    spells => l.combatSectionSpells,
    resources => l.combatSectionResources,
    status => l.combatSectionStatus,
    more => l.combatSectionMore,
  };
}

String combatSectionPreference(String characterId) => 'character.$characterId.combatSection';

List<CombatSection> combatSectionsOf(CharacterDetail character) => [
  CombatSection.actions,
  if (character.spells.isNotEmpty ||
      regularSlots(character).isNotEmpty ||
      pactSlotsOf(character) != null ||
      hasClassSpellRows(character))
    CombatSection.spells,
  if (hasResources(character)) CombatSection.resources,
  CombatSection.status,
  CombatSection.more,
];

const wideCombatWidth = 840.0;

const sideColumnWidth = 400.0;

const sectionBarHeight = 48.0;
