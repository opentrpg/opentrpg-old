import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/character_refresh.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../session/party_controller.dart';
import 'encounter_models.dart';
import 'encounter_repository.dart';
import 'hp_change.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// The fight in progress of a campaign as the DM sees it. Every mutation
/// rethrows errors for the UI; hit point changes keep an undo history
/// ([encounterHistoryProvider]).
class EncounterController extends AsyncNotifier<Encounter> {
  EncounterController(this.campaignId);

  final String campaignId;

  EncounterRepository get _repository => ref.read(encounterRepositoryProvider);

  @override
  Future<Encounter> build() {
    // A character's sheet changed somewhere else (the player healed, a rest...).
    ref.watch(campaignCharactersChangedProvider(campaignId));
    return _repository.get(campaignId);
  }

  Encounter get _current => state.value ?? const Encounter();

  Future<void> _write(Future<Encounter> Function() action) async {
    state = AsyncData(await action());
  }

  Future<void> addCreature(String index, {int count = 1}) =>
      _write(() => _repository.add(campaignId, creatureIndex: index, count: count));

  /// Every player character of the campaign not in the fight yet, at once.
  Future<void> addParty() => _write(() => _repository.add(campaignId, party: true));

  Future<void> addCharacter(String characterId) =>
      _write(() => _repository.add(campaignId, characterId: characterId));

  Future<void> rename(String combatantId, String name) =>
      _write(() => _repository.update(campaignId, combatantId, name: name));

  Future<void> setInitiative(String combatantId, int? initiative) => _write(
    () => _repository.update(
      campaignId,
      combatantId,
      initiative: initiative,
      clearInitiative: initiative == null,
    ),
  );

  Future<void> setAttitude(String combatantId, Attitude attitude) =>
      _write(() => _repository.update(campaignId, combatantId, attitude: attitude));

  Future<void> setPortrait(String combatantId, String? fileId) => _write(
    () => _repository.update(
      campaignId,
      combatantId,
      portraitFileId: fileId,
      clearPortrait: fileId == null,
    ),
  );

  Future<void> remove(String combatantId) => _write(() => _repository.remove(campaignId, combatantId));

  Future<void> nextTurn() => _write(() => _repository.turn(campaignId, next: true));

  Future<void> previousTurn() => _write(() => _repository.turn(campaignId, next: false));

  /// Ends the fight; the undo history goes with it.
  /// Ends the fight: monsters and other NPCs leave, the allies stay without
  /// initiative for the next one.
  Future<void> end() async {
    await _write(() => _repository.end(campaignId));
    ref.read(encounterHistoryProvider(campaignId).notifier).clear();
  }

  Future<void> clear() async {
    await _write(() => _repository.clear(campaignId));
    ref.read(encounterHistoryProvider(campaignId).notifier).clear();
  }

  /// Applies [entry] to every combatant of [combatantIds] in one write and
  /// records how to undo it. Returns the description of the change.
  Future<String> applyHp(List<String> combatantIds, HpEntry entry) async {
    final before = [for (final id in combatantIds) ?_current.byId(id)];
    if (before.isEmpty) return '';
    final changes = [
      for (final c in before)
        HitPointsChange(
          combatantId: c.id,
          delta: switch (entry.kind) {
            HpChangeKind.damage => -entry.amount,
            HpChangeKind.heal => entry.amount,
            HpChangeKind.temporary => null,
          },
          grantTemporary: entry.kind == HpChangeKind.temporary ? entry.amount : null,
        ),
    ];
    await _write(() => _repository.hitPoints(campaignId, changes));
    _refreshSheets(before);
    final description = describeHpEntry(entry, before.length == 1 ? before.single.name : '${before.length} combatientes');
    ref.read(encounterHistoryProvider(campaignId).notifier).push(
      EncounterUndo(
        description: description,
        changes: [
          for (final c in before)
            HitPointsChange(
              combatantId: c.id,
              setCurrent: c.hitPointsCurrent,
              setTemporary: c.temporaryHitPoints,
            ),
        ],
      ),
    );
    return description;
  }

  /// Undoes the last hit point change; returns its description, or null when
  /// there is nothing to undo.
  Future<String?> undo() async {
    final history = ref.read(encounterHistoryProvider(campaignId).notifier);
    final last = history.peek();
    if (last == null) return null;
    final present = [
      for (final change in last.changes)
        if (_current.byId(change.combatantId) != null) change,
    ];
    if (present.isNotEmpty) {
      await _write(() => _repository.hitPoints(campaignId, present));
      _refreshSheets([for (final change in present) ?_current.byId(change.combatantId)]);
    }
    history.pop();
    return last.description;
  }

  /// The sheets of the characters touched show their new hit points.
  void _refreshSheets(List<Combatant> touched) {
    if (!touched.any((c) => c.isCharacter)) return;
    ref.invalidate(characterControllerProvider);
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
    ref.invalidate(partyControllerProvider(campaignId));
  }
}

final encounterControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EncounterController, Encounter, String>(EncounterController.new, retry: _noRetry);

/// "−7 PG a Lobo", "+5 PG a 3 combatientes", "8 PG temporales a Mirela".
String describeHpEntry(HpEntry entry, String who) => switch (entry.kind) {
  HpChangeKind.damage => '−${entry.amount} daño a $who',
  HpChangeKind.heal => '+${entry.amount} curación a $who',
  HpChangeKind.temporary => '${entry.amount} temporales a $who',
};

/// One hit point change that can be undone: the exact values to put back.
class EncounterUndo {
  const EncounterUndo({required this.description, required this.changes});

  final String description;
  final List<HitPointsChange> changes;
}

/// The hit point changes of the fight, most recent last (at most [limit]).
class EncounterHistory extends Notifier<List<EncounterUndo>> {
  EncounterHistory(this.campaignId);

  final String campaignId;

  static const limit = 30;

  @override
  List<EncounterUndo> build() => const [];

  void push(EncounterUndo undo) {
    final next = [...state, undo];
    state = next.length > limit ? next.sublist(next.length - limit) : next;
  }

  EncounterUndo? peek() => state.isEmpty ? null : state.last;

  void pop() {
    if (state.isNotEmpty) state = state.sublist(0, state.length - 1);
  }

  void clear() => state = const [];
}

final encounterHistoryProvider = NotifierProvider.family<EncounterHistory, List<EncounterUndo>, String>(
  EncounterHistory.new,
);
