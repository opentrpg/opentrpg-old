import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';
import 'package:opentrpg_dnd5e/encounter/own_encounter.dart';

import 'encounter_builders.dart';
export 'encounter_builders.dart';

class FakeEncounterRepository implements EncounterRepository {
  FakeEncounterRepository({
    List<Combatant> combatants = const [],
    this.round = 1,
    this.activeId,
    this.party = const [],
  }) : combatants = [...combatants];

  final List<Combatant> party;
  final List<Combatant> combatants;
  int round;
  String? activeId;
  Object? error;
  final List<List<HitPointsChange>> hitPointCalls = [];
  final List<String> added = [];
  final List<List<String>> groups = [];
  final Set<String> ownCharacterIds = {};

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
    List<String>? characterIds,
    String? creatureIndex,
    int? count,
    int? initiative,
    bool party = false,
  }) async {
    if (error != null) throw error!;
    if (characterIds != null) {
      groups.add(characterIds);
      for (final id in characterIds) {
        combatants.add(makeCharacterCombatant(id: id, characterId: id, name: id));
      }
      return _state;
    }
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
      (c) => copyCombatant(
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
  Future<OwnEncounter> mine(String campaignId) async => OwnEncounter(
    round: round,
    turnsStarted: activeId != null,
    combatants: [
      for (final c in _ordered())
        if (ownCharacterIds.contains(c.characterId) && _underway)
          OwnCombatant(
            id: c.id,
            characterId: c.characterId!,
            name: c.name,
            initiative: c.initiative,
          ),
    ],
  );

  bool get _underway =>
      activeId != null ||
      combatants.any((c) => c.initiative != null || c.isCreature || c.attitude != Attitude.ally);

  @override
  Future<OwnEncounter> setOwnInitiative(String campaignId, String id, int initiative) async {
    _replace(id, (c) => copyCombatant(c, initiative: initiative));
    return mine(campaignId);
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
      _replace(c.id, (c) => copyCombatant(c, clearInitiative: true));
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
        return copyCombatant(c, current: current, temporary: temp);
      });
    }
    return _state;
  }
}
