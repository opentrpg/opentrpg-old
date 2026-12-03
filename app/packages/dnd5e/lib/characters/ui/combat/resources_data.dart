import '../../models.dart';
import 'panel/panel_rows.dart';

List<SpellSlot> regularSlots(CharacterDetail character) {
  final source = character.combat.spellSlots.isNotEmpty
      ? character.combat.spellSlots
      : character.spellSlots;
  return [
    for (final s in source)
      if (s.level > 0 && s.max > 0) s,
  ]..sort((a, b) => a.level.compareTo(b.level));
}

SpellSlot? pactSlotsOf(CharacterDetail character) {
  final pact = character.combat.pactSlots;
  if (pact != null && pact.max > 0) return pact;
  for (final s in character.spellSlots) {
    if (s.level == 0 && s.max > 0) return s;
  }
  return null;
}

bool canRestoreResource(CharacterResource resource, {required bool isDm}) =>
    isDm || !resource.isAuto || resource.playerRestore;

Set<String> panelOwnedResources(CharacterDetail character) => {
  for (final panel in character.combat.panels)
    for (final row in panel.rows) ...[
      if (row is PoolRow) ?row.resource,
      if (!(row is ActionRow && row.effects.isEmpty)) ?row.header.costResource,
    ],
};

List<CharacterResource> resourcesOf(CharacterDetail character) =>
    character.combat.resources.isNotEmpty ? character.combat.resources : character.resources;

bool hasResources(CharacterDetail character) => resourcesOf(character).any((r) => r.max > 0);
