import 'package:material_ui/material_ui.dart';

import '../../models.dart';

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

  Set<String> get conditionIndexes => {for (final c in conditions) c.index};
}

sealed class UndoPlan {
  const UndoPlan();
}

class UndoNothing extends UndoPlan {
  const UndoNothing();
}

class UndoConflict extends UndoPlan {
  const UndoConflict();
}

class UndoWrite extends UndoPlan {
  const UndoWrite(this.patch);

  final CombatPatch patch;
}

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
  final added = after.conditionIndexes.difference(before.conditionIndexes);
  final removed = before.conditionIndexes.difference(after.conditionIndexes);
  final concentrationLost = before.concentratingOn != null && after.concentratingOn == null;
  final concentrationGained = before.concentratingOn != after.concentratingOn && !concentrationLost;

  final touched =
      fields.any((f) => f(before) != f(after)) ||
      added.isNotEmpty ||
      removed.isNotEmpty ||
      concentrationLost ||
      concentrationGained;
  if (!touched) return const UndoNothing();

  final now = current.conditionIndexes;
  final conflict =
      fields.any(moved) ||
      added.any((i) => !now.contains(i)) ||
      removed.any(now.contains) ||
      ((concentrationLost || concentrationGained) &&
          current.concentratingOn != after.concentratingOn) ||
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
