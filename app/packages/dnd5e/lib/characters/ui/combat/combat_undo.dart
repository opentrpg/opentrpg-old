import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/connectivity.dart' show canWriteProvider;
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart' show needsConnectionMessage;
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_support.dart';

/// How long the message of an undoable combat change stays on screen.
const combatUndoDuration = Duration(seconds: 5);

/// Message when the character changed after the change to undo.
String changedSinceMessage(String name) => '$name ha cambiado desde entonces: no se deshace.';

/// The combat tracking of a character that a change can touch and an undo
/// puts back: hit points, temporary hit points, death saves, exhaustion,
/// conditions and the spell concentration.
@immutable
class CombatSnapshot {
  const CombatSnapshot({
    required this.hitPoints,
    required this.temporaryHitPoints,
    required this.deathSaveSuccesses,
    required this.deathSaveFailures,
    required this.exhaustionLevel,
    required this.conditions,
    required this.concentratingOn,
  });

  factory CombatSnapshot.of(CharacterDetail c) => CombatSnapshot(
    hitPoints: c.hitPointsCurrent,
    temporaryHitPoints: c.temporaryHitPoints,
    deathSaveSuccesses: c.deathSaveSuccesses,
    deathSaveFailures: c.deathSaveFailures,
    exhaustionLevel: c.exhaustionLevel,
    conditions: c.conditions,
    concentratingOn: c.concentratingOnSpellIndex,
  );

  final int hitPoints;
  final int temporaryHitPoints;
  final int deathSaveSuccesses;
  final int deathSaveFailures;
  final int exhaustionLevel;
  final List<CharacterCondition> conditions;
  final String? concentratingOn;

  Set<String> get _conditionIndexes => {for (final c in conditions) c.index};
}

/// The result of planning an undo ([planUndo]).
sealed class UndoPlan {
  const UndoPlan();
}

/// The change touched nothing: there is nothing to undo.
class UndoNothing extends UndoPlan {
  const UndoNothing();
}

/// Something the change touched was changed again since (by this device or
/// another one, through a real-time event): undoing would overwrite it.
class UndoConflict extends UndoPlan {
  const UndoConflict();
}

/// The single write that undoes the change.
class UndoWrite extends UndoPlan {
  const UndoWrite(this.patch);

  final CombatPatch patch;
}

/// Plans the undo of a change from [before] to [after] on the character as
/// it is now ([current]). Only what the change touched is put back, so a
/// later change of something else is kept: the conditions it added are
/// removed and the ones it removed come back (the others stay as they are
/// now); every other value it touched goes back to [before]. When any of
/// them no longer holds what the change left ([after]), the plan is
/// [UndoConflict].
UndoPlan planUndo({
  required CombatSnapshot before,
  required CombatSnapshot after,
  required CombatSnapshot current,
}) {
  int? scalar(int Function(CombatSnapshot s) read) =>
      read(before) == read(after) ? null : read(before);
  bool moved(int Function(CombatSnapshot s) read) =>
      read(before) != read(after) && read(current) != read(after);

  final fields = <int Function(CombatSnapshot s)>[
    (s) => s.hitPoints,
    (s) => s.temporaryHitPoints,
    (s) => s.deathSaveSuccesses,
    (s) => s.deathSaveFailures,
    (s) => s.exhaustionLevel,
  ];
  final added = after._conditionIndexes.difference(before._conditionIndexes);
  final removed = before._conditionIndexes.difference(after._conditionIndexes);
  final concentrationLost = before.concentratingOn != null && after.concentratingOn == null;
  final concentrationGained = before.concentratingOn != after.concentratingOn && !concentrationLost;

  final touched =
      fields.any((f) => f(before) != f(after)) ||
      added.isNotEmpty ||
      removed.isNotEmpty ||
      concentrationLost ||
      concentrationGained;
  if (!touched) return const UndoNothing();

  final now = current._conditionIndexes;
  final conflict =
      fields.any(moved) ||
      added.any((i) => !now.contains(i)) ||
      removed.any(now.contains) ||
      ((concentrationLost || concentrationGained) &&
          current.concentratingOn != after.concentratingOn) ||
      // A concentration the patch cannot clear (only a new concentration ends it).
      concentrationGained;
  if (conflict) return const UndoConflict();

  final conditionsTouched = added.isNotEmpty || removed.isNotEmpty;
  return UndoWrite(
    CombatPatch(
      hitPointsCurrent: scalar((s) => s.hitPoints),
      temporaryHitPoints: scalar((s) => s.temporaryHitPoints),
      deathSaveSuccesses: scalar((s) => s.deathSaveSuccesses),
      deathSaveFailures: scalar((s) => s.deathSaveFailures),
      exhaustionLevel: scalar((s) => s.exhaustionLevel),
      conditions: !conditionsTouched
          ? null
          : [
              for (final c in current.conditions)
                if (!added.contains(c.index)) c,
              for (final c in before.conditions)
                if (removed.contains(c.index)) c,
            ],
      concentratingOnSpellIndex: concentrationLost ? before.concentratingOn : null,
    ),
  );
}

/// Runs a combat change of [characterId] ([action], through [runCombat]) and,
/// when it changed something, shows for [combatUndoDuration] what happened
/// ([describe], from the state before and after) with "Deshacer". Deshacer
/// puts the previous state back with a single write ([planUndo]); if the
/// character changed again since, or there is no connection, it says so
/// instead. Every message undoes only its own change. Returns whether
/// [action] succeeded.
Future<bool> runUndoableCombat(
  BuildContext context,
  WidgetRef ref, {
  required String characterId,
  required Future<void> Function() action,
  required FutureOr<String?> Function(CharacterDetail before, CharacterDetail after) describe,
}) async {
  // Resolved up front: the widget may be gone when "Deshacer" is pressed.
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  CharacterDetail? read() => container.read(characterControllerProvider(characterId)).value;

  final before = read();
  final done = await runCombat(context, action);
  final after = read();
  if (!done || before == null || after == null) return done;
  final from = CombatSnapshot.of(before);
  final to = CombatSnapshot.of(after);
  final message = await describe(before, after);
  if (message == null || planUndo(before: from, after: to, current: to) is UndoNothing) {
    return done;
  }

  Future<void> undo() async {
    void show(String text) => showAppMessageWith(messenger, text);
    if (!container.read(canWriteProvider)) {
      show(needsConnectionMessage);
      return;
    }
    final current = read();
    if (current == null) return;
    switch (planUndo(before: from, after: to, current: CombatSnapshot.of(current))) {
      case UndoNothing():
        return;
      case UndoConflict():
        show(changedSinceMessage(current.name));
      case UndoWrite(:final patch):
        try {
          await container
              .read(dnd5eCharacterControllerProvider(characterId).notifier)
              .patchCombat(patch);
          show('Deshecho: $message.');
        } catch (error) {
          show(describeCombatError(error));
        }
    }
  }

  showAppMessageWith(
    messenger,
    message,
    key: const Key('combat-undo-message'),
    duration: combatUndoDuration,
    persist: false,
    action: SnackBarAction(
      key: const Key('combat-undo'),
      label: 'Deshacer',
      onPressed: undo,
    ),
  );
  return done;
}

/// "−7 PG a Thorin": a damage of [amount], followed by what it meant for the
/// concentration ([concentration], the messages of the concentration flow):
/// "−7 PG a Thorin · Pierdes la concentración en Bless.".
String damageMessage(CharacterDetail after, int amount, {List<String> concentration = const []}) =>
    ['−$amount PG a ${after.name}', ...concentration].join(' · ');

/// "+5 PG a Thorin" (what the hit points went up), or null when they did not.
String? healMessage(CharacterDetail before, CharacterDetail after) {
  final healed = after.hitPointsCurrent - before.hitPointsCurrent;
  return healed <= 0 ? null : '+$healed PG a ${after.name}';
}

/// "+3 PG temporales a Thorin" or "−2 PG temporales a Thorin", or null when
/// they did not change.
String? temporaryMessage(CharacterDetail before, CharacterDetail after) {
  final delta = after.temporaryHitPoints - before.temporaryHitPoints;
  if (delta == 0) return null;
  return '${delta > 0 ? '+' : '−'}${delta.abs()} PG temporales a ${after.name}';
}
