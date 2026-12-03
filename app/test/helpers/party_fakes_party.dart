import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';
import 'package:opentrpg_dnd5e/session/level_grant.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart';

import 'fakes.dart';

PartyMember makePartyMember({
  String id = 'ch1',
  String name = 'Thorin',
  String? ownerUserId = 'u1',
  String classIndex = 'fighter',
  int level = 3,
  int hitPointsCurrent = 20,
  int hitPointsMax = 28,
  int temporaryHitPoints = 0,
  List<CharacterCondition> conditions = const [],
  String? concentratingOnSpellIndex,
  int deathSaveSuccesses = 0,
  int deathSaveFailures = 0,
  bool isDead = false,
  PendingRest? pendingRest,
  int? pendingLevelUpTo,
  bool inspiration = false,
  int inspirationMax = 1,
}) => PartyMember(
  id: id,
  name: name,
  ownerUserId: ownerUserId,
  classes: [
    CharacterClass(
      classIndex: classIndex,
      className: classIndex[0].toUpperCase() + classIndex.substring(1),
      level: level,
    ),
  ],
  level: level,
  hitPointsCurrent: hitPointsCurrent,
  hitPointsMax: hitPointsMax,
  temporaryHitPoints: temporaryHitPoints,
  armorClass: 17,
  initiative: 2,
  passivePerception: 11,
  conditions: conditions,
  concentratingOnSpellIndex: concentratingOnSpellIndex,
  deathSaveSuccesses: deathSaveSuccesses,
  deathSaveFailures: deathSaveFailures,
  isDead: isDead,
  pendingRest: pendingRest,
  pendingLevelUpTo: pendingLevelUpTo,
  inspiration: inspiration,
  inspirationMax: inspirationMax,
);

PartyMember _copy(
  PartyMember m, {
  int? hitPointsCurrent,
  int? hitPointsMax,
  int? temporaryHitPoints,
  List<CharacterCondition>? conditions,
  int? pendingLevelUpTo,
}) => PartyMember(
  id: m.id,
  name: m.name,
  ownerUserId: m.ownerUserId,
  classes: m.classes,
  level: m.level,
  hitPointsCurrent: hitPointsCurrent ?? m.hitPointsCurrent,
  hitPointsMax: hitPointsMax ?? m.hitPointsMax,
  temporaryHitPoints: temporaryHitPoints ?? m.temporaryHitPoints,
  armorClass: m.armorClass,
  initiative: m.initiative,
  passivePerception: m.passivePerception,
  conditions: conditions ?? m.conditions,
  concentratingOnSpellIndex: m.concentratingOnSpellIndex,
  deathSaveSuccesses: m.deathSaveSuccesses,
  deathSaveFailures: m.deathSaveFailures,
  pendingRest: m.pendingRest,
  pendingLevelUpTo: pendingLevelUpTo ?? m.pendingLevelUpTo,
  inspiration: m.inspiration,
  inspirationMax: m.inspirationMax,
);

class FakePartyRepository implements PartyRepository {
  FakePartyRepository({List<PartyMember> members = const []}) : members = [...members];

  final List<PartyMember> members;
  Object? error;
  final List<({PartyRestKind kind, List<String>? characterIds})> rests = [];
  final List<List<PartyAdjustment>> adjustments = [];
  final List<List<String>?> grants = [];
  final List<List<String>?> newDays = [];
  final List<List<String>?> revokes = [];

  List<LevelGrant> levelGrantList = [];

  @override
  Future<List<LevelGrant>> levelGrants(String campaignId, {int? limit}) async {
    if (error != null) throw error!;
    return [...levelGrantList];
  }

  bool _reaches(PartyMember m, List<String>? ids) =>
      ids == null ? m.ownerUserId != null : ids.contains(m.id);

  @override
  Future<List<PartyMember>> party(String campaignId) async {
    if (error != null) throw error!;
    return [...members];
  }

  @override
  Future<List<PartyMember>> rest(
    String campaignId,
    PartyRestKind kind, {
    List<String>? characterIds,
  }) async {
    if (error != null) throw error!;
    rests.add((kind: kind, characterIds: characterIds));
    if (kind == PartyRestKind.long) {
      for (var i = 0; i < members.length; i++) {
        final m = members[i];
        if (_reaches(m, characterIds)) {
          members[i] = _copy(m, hitPointsCurrent: m.hitPointsMax, temporaryHitPoints: 0);
        }
      }
    }
    return [...members];
  }

  @override
  Future<List<PartyMember>> newDay(String campaignId, {List<String>? characterIds}) async {
    if (error != null) throw error!;
    newDays.add(characterIds);
    return [...members];
  }

  @override
  Future<List<PartyMember>> grantLevel(String campaignId, {List<String>? characterIds}) async {
    if (error != null) throw error!;
    grants.add(characterIds);
    for (var i = 0; i < members.length; i++) {
      final m = members[i];
      if (_reaches(m, characterIds) && m.pendingLevelUpTo == null) {
        members[i] = _copy(m, pendingLevelUpTo: m.level + 1);
      }
    }
    return [...members];
  }

  @override
  Future<List<PartyMember>> revokeLevel(String campaignId, {List<String>? characterIds}) async {
    if (error != null) throw error!;
    revokes.add(characterIds);
    return [...members];
  }

  @override
  Future<PartyAdjustResult> adjust(String campaignId, List<PartyAdjustment> list) async {
    if (error != null) throw error!;
    adjustments.add(list);
    for (final a in list) {
      final i = members.indexWhere((m) => m.id == a.characterId);
      if (i < 0) throw dioError(404);
      var m = members[i];
      if (a.temporaryHitPoints != null) m = _copy(m, temporaryHitPoints: a.temporaryHitPoints);
      final delta = a.hitPointsDelta;
      if (delta != null && delta < 0) {
        final absorbed = (-delta).clamp(0, m.temporaryHitPoints);
        final rest = -delta - absorbed;
        m = _copy(
          m,
          temporaryHitPoints: m.temporaryHitPoints - absorbed,
          hitPointsCurrent: (m.hitPointsCurrent - rest).clamp(0, m.hitPointsMax),
        );
      } else if (delta != null) {
        m = _copy(m, hitPointsCurrent: (m.hitPointsCurrent + delta).clamp(0, m.hitPointsMax));
      }
      if (a.hitPointsMax != null && a.hitPointsMax! > 0) m = _copy(m, hitPointsMax: a.hitPointsMax);
      final removed = a.removeConditions ?? const [];
      m = _copy(
        m,
        conditions: [
          for (final c in m.conditions)
            if (!removed.contains(c.index)) c,
          for (final c in a.addConditions ?? const <CharacterCondition>[])
            if (!m.conditions.any((e) => e.index == c.index)) c,
        ],
      );
      members[i] = m;
    }
    return PartyAdjustResult(members: [...members], damage: [...nextDamage]);
  }

  List<DamageOutcome> nextDamage = [];
}
