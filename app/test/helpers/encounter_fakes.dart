import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import 'party_fakes.dart';

/// A creature in the fight as the server would send it: a goblin at 7/7 HP.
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

/// A character of the party in the fight: a player's ally by default, an
/// NPC of the DM when [ownerUserId] is null.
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

Combatant _with(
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
  );
}

/// The fight in memory with the server's rules for creatures: damage takes
/// the temporary hit points first and stops at 0, healing stops at the
/// maximum, temporary hit points keep the higher value.
class FakeEncounterRepository implements EncounterRepository {
  FakeEncounterRepository({
    List<Combatant> combatants = const [],
    this.round = 1,
    this.activeId,
    this.party = const [],
  }) : combatants = [...combatants];

  /// The player characters "Empezar combate" brings in.
  final List<Combatant> party;

  final List<Combatant> combatants;
  int round;
  String? activeId;
  Object? error;
  final List<List<HitPointsChange>> hitPointCalls = [];
  final List<String> added = [];

  List<Combatant> _ordered() {
    final list = [...combatants];
    int key(Combatant c) => c.initiative ?? -999;
    list.sort((a, b) {
      final byInit = key(b).compareTo(key(a));
      return byInit != 0 ? byInit : b.initiativeBonus.compareTo(a.initiativeBonus);
    });
    return list;
  }

  Encounter get _state =>
      Encounter(round: round, activeCombatantId: activeId, combatants: _ordered());

  void _replace(String id, Combatant Function(Combatant) change) {
    final i = combatants.indexWhere((c) => c.id == id);
    combatants[i] = change(combatants[i]);
  }

  @override
  Future<Encounter> get(String campaignId) async {
    if (error != null) throw error!;
    return _state;
  }

  @override
  Future<Encounter> add(
    String campaignId, {
    String? characterId,
    String? creatureIndex,
    int? count,
    int? initiative,
    bool party = false,
  }) async {
    if (error != null) throw error!;
    if (party) {
      for (final member in this.party) {
        if (combatants.every((c) => c.characterId != member.characterId)) combatants.add(member);
      }
      return _state;
    }
    for (var i = 0; i < (count ?? 1); i++) {
      final id = 'new${combatants.length}';
      added.add(creatureIndex ?? characterId!);
      combatants.add(
        makeCreatureCombatant(
          id: id,
          index: creatureIndex ?? 'x',
          name: i == 0 ? 'Nuevo' : 'Nuevo ${i + 1}',
        ),
      );
    }
    return _state;
  }

  @override
  Future<Encounter> update(
    String campaignId,
    String combatantId, {
    String? name,
    int? initiative,
    bool clearInitiative = false,
    Attitude? attitude,
    String? portraitFileId,
    bool clearPortrait = false,
  }) async {
    if (error != null) throw error!;
    _replace(
      combatantId,
      (c) => _with(
        c,
        initiative: initiative,
        clearInitiative: clearInitiative,
        attitude: attitude,
        portrait: portraitFileId,
        clearPortrait: clearPortrait,
      ),
    );
    return _state;
  }

  @override
  Future<Encounter> remove(String campaignId, String combatantId) async {
    combatants.removeWhere((c) => c.id == combatantId);
    return _state;
  }

  @override
  Future<Encounter> turn(String campaignId, {required bool next}) async {
    final order = _ordered();
    final i = order.indexWhere((c) => c.id == activeId);
    if (next) {
      if (i == order.length - 1) round++;
      activeId = order[i < 0 ? 0 : (i + 1) % order.length].id;
    } else if (i > 0) {
      activeId = order[i - 1].id;
    }
    return _state;
  }

  @override
  Future<Encounter> end(String campaignId) async {
    combatants.removeWhere((c) => c.isCreature || c.attitude != Attitude.ally);
    for (final c in [...combatants]) {
      _replace(c.id, (c) => _with(c, clearInitiative: true));
    }
    round = 1;
    activeId = null;
    return _state;
  }

  @override
  Future<Encounter> clear(String campaignId) async {
    combatants.clear();
    round = 1;
    activeId = null;
    return _state;
  }

  @override
  Future<Encounter> hitPoints(String campaignId, List<HitPointsChange> changes) async {
    if (error != null) throw error!;
    hitPointCalls.add(changes);
    for (final change in changes) {
      _replace(change.combatantId, (c) {
        var current = change.setCurrent ?? c.hitPointsCurrent;
        var temp = change.setTemporary ?? c.temporaryHitPoints;
        if (change.grantTemporary case final g? when g > temp) temp = g;
        final delta = change.delta ?? 0;
        if (delta < 0) {
          final absorbed = -delta < temp ? -delta : temp;
          temp -= absorbed;
          current = (current - (-delta - absorbed)).clamp(0, c.hitPointsMax);
        } else if (delta > 0) {
          current = (current + delta).clamp(0, c.hitPointsMax);
        }
        return _with(c, current: current, temporary: temp);
      });
    }
    return _state;
  }
}
