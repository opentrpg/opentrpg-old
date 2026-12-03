import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';

import 'party_fakes.dart';

Combatant makeCreatureCombatant({
  String id = 'k1',
  String name = 'Goblin',
  String index = 'goblin',
  int? initiative,
  int bonus = 2,
  Attitude attitude = Attitude.enemy,
  int hitPointsMax = 7,
  int? hitPointsCurrent,
  int temporaryHitPoints = 0,
  int armorClass = 15,
}) {
  final current = hitPointsCurrent ?? hitPointsMax;
  return Combatant(
    id: id,
    isCreature: true,
    name: name,
    creatureIndex: index,
    initiative: initiative,
    initiativeBonus: bonus,
    attitude: attitude,
    armorClass: armorClass,
    hitPointsMax: hitPointsMax,
    hitPointsCurrent: current,
    temporaryHitPoints: temporaryHitPoints,
    isDown: current == 0,
  );
}

Combatant makeCharacterCombatant({
  String id = 'p1',
  String characterId = 'ch1',
  String name = 'Mirela',
  String? ownerUserId = 'p2',
  int? initiative,
  Attitude attitude = Attitude.ally,
}) {
  final member = makePartyMember(id: characterId, name: name, ownerUserId: ownerUserId);
  return Combatant(
    id: id,
    isCreature: false,
    name: name,
    characterId: characterId,
    initiative: initiative,
    initiativeBonus: 0,
    attitude: attitude,
    armorClass: member.armorClass,
    hitPointsMax: member.hitPointsMax,
    hitPointsCurrent: member.hitPointsCurrent,
    temporaryHitPoints: member.temporaryHitPoints,
    isDown: member.hitPointsCurrent == 0,
    character: member,
  );
}

Combatant copyCombatant(
  Combatant c, {
  int? initiative,
  bool clearInitiative = false,
  Attitude? attitude,
  int? current,
  int? temporary,
  String? portrait,
  bool clearPortrait = false,
}) {
  final hp = current ?? c.hitPointsCurrent;
  return Combatant(
    id: c.id,
    isCreature: c.isCreature,
    name: c.name,
    characterId: c.characterId,
    creatureIndex: c.creatureIndex,
    initiative: clearInitiative ? null : initiative ?? c.initiative,
    initiativeBonus: c.initiativeBonus,
    attitude: attitude ?? c.attitude,
    portraitFileId: clearPortrait ? null : portrait ?? c.portraitFileId,
    portraitUrl: clearPortrait
        ? null
        : portrait == null
        ? c.portraitUrl
        : '/api/v1/files/$portrait',
    armorClass: c.armorClass,
    hitPointsMax: c.hitPointsMax,
    hitPointsCurrent: hp,
    temporaryHitPoints: temporary ?? c.temporaryHitPoints,
    isDown: hp == 0,
    character: c.character,
    entity: c.entity,
  );
}
