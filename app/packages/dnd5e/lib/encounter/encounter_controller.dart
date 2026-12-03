import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/character_refresh.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../l10n/dnd5e_l10n.dart';
import '../session/party_controller.dart';
import 'encounter_models.dart';
import 'encounter_repository.dart';
import 'hp_change.dart';

Duration? _noRetry(int retryCount, Object error) => null;

class EncounterController extends AsyncNotifier<Encounter> {
  EncounterController(this.campaignId);

  final String campaignId;

  EncounterRepository get _repository => ref.read(encounterRepositoryProvider);

  @override
  Future<Encounter> build() {
    ref.watch(campaignCharactersChangedProvider(campaignId));
    ref.listen(characterDeltaFeedProvider(campaignId), (_, _) => ref.invalidateSelf());
    return _repository.get(campaignId);
  }

  Encounter get _current => state.value ?? const Encounter();

  Future<void> _write(Future<Encounter> Function() action) async {
    state = AsyncData(await action());
  }

  Future<void> addCreature(String index, {int count = 1}) =>
      _write(() => _repository.add(campaignId, creatureIndex: index, count: count));

  Future<void> addParty() => _write(() => _repository.add(campaignId, party: true));

  Future<void> addCharacters(List<String> characterIds) =>
      _write(() => _repository.add(campaignId, characterIds: characterIds));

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

  Future<void> remove(String combatantId) =>
      _write(() => _repository.remove(campaignId, combatantId));

  Future<void> nextTurn() => _write(() => _repository.turn(campaignId, next: true));

  Future<void> previousTurn() => _write(() => _repository.turn(campaignId, next: false));

  Future<void> end() async {
    await _write(() => _repository.end(campaignId));
    ref.read(encounterHistoryProvider(campaignId).notifier).clear();
  }

  Future<void> clear() async {
    await _write(() => _repository.clear(campaignId));
    ref.read(encounterHistoryProvider(campaignId).notifier).clear();
  }

  Future<String> applyHp(
    Dnd5eLocalizations l,
    List<String> combatantIds,
    HpEntry entry, {
    bool toEntity = false,
  }) async {
    final before = [for (final id in combatantIds) ?_current.byId(id)];
    if (before.isEmpty) return '';
    final entity = toEntity && before.length == 1 ? before.single.entity : null;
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
          entityId: entity?.id,
        ),
    ];
    await _write(() => _repository.hitPoints(campaignId, changes));
    _refreshSheets(before);
    final description = describeHpEntry(
      l,
      entry,
      entity?.name ??
          (before.length == 1 ? before.single.name : l.encounterCombatantsCount(before.length)),
    );
    ref
        .read(encounterHistoryProvider(campaignId).notifier)
        .push(
          EncounterUndo(
            description: description,
            changes: [
              for (final c in before)
                HitPointsChange(
                  combatantId: c.id,
                  setCurrent: entity?.hitPointsCurrent ?? c.hitPointsCurrent,
                  setTemporary: entity?.hitPointsTemp ?? c.temporaryHitPoints,
                  entityId: entity?.id,
                ),
            ],
          ),
        );
    return description;
  }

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

  void _refreshSheets(List<Combatant> touched) {
    if (!touched.any((c) => c.isCharacter)) return;
    ref.invalidate(characterControllerProvider);
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
    ref.invalidate(partyControllerProvider(campaignId));
  }
}

final encounterControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EncounterController, Encounter, String>(EncounterController.new, retry: _noRetry);

String describeHpEntry(Dnd5eLocalizations l, HpEntry entry, String who) => switch (entry.kind) {
  HpChangeKind.damage => l.hpBlockDescribeDamage(entry.amount, who),
  HpChangeKind.heal => l.hpBlockDescribeHeal(entry.amount, who),
  HpChangeKind.temporary => l.hpBlockDescribeTemporary(entry.amount, who),
};

class EncounterUndo {
  const EncounterUndo({required this.description, required this.changes});

  final String description;
  final List<HitPointsChange> changes;
}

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

final encounterHistoryProvider =
    NotifierProvider.family<EncounterHistory, List<EncounterUndo>, String>(EncounterHistory.new);
