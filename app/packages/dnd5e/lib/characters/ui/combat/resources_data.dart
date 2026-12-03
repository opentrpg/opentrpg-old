import '../../models.dart';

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

const sorceryPointsKey = 'sorcery-points';

const tidesOfChaosSuffix = 'tides-of-chaos';

bool canRestoreResource(CharacterResource resource, {required bool isDm}) =>
    isDm ||
    !resource.isAuto ||
    resource.key == sorceryPointsKey ||
    (resource.key?.endsWith(tidesOfChaosSuffix) ?? false);

List<CharacterResource> resourcesOf(CharacterDetail character) =>
    character.combat.resources.isNotEmpty ? character.combat.resources : character.resources;

bool hasResources(CharacterDetail character) =>
    resourcesOf(character).any((r) => r.max > 0) || character.combat.onceSinceLongRest.isNotEmpty;
