import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_undo.dart';

import 'combat_undo_fixtures.dart';

void main() {
  group('planUndo', () {
    test('damage goes back to its hit points and temporary ones', () {
      final plan = planUndo(
        before: snap(),
        after: snap(hp: 16, temp: 0),
        current: snap(hp: 16, temp: 0),
      );
      final patch = (plan as UndoWrite).patch;
      expect(patch.toJson(), {'hitPointsCurrent': 20, 'temporaryHitPoints': 3});
    });

    test('damage that ended concentration gives it back in the same write', () {
      final plan = planUndo(
        before: snap(hp: 5, temp: 0, concentration: 'bless', conditions: ['concentration']),
        after: snap(hp: 0, temp: 0),
        current: snap(hp: 0, temp: 0),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'hitPointsCurrent': 5,
        'conditions': [
          {'index': 'concentration'},
        ],
        'concentratingOnSpellIndex': 'bless',
      });
    });

    test('healing that raised from 0 HP gives back the death saving throws', () {
      final plan = planUndo(
        before: snap(hp: 0, temp: 0, successes: 1, failures: 2),
        after: snap(hp: 4, temp: 0),
        current: snap(hp: 4, temp: 0),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'hitPointsCurrent': 0,
        'deathSaveSuccesses': 1,
        'deathSaveFailures': 2,
      });
    });

    test('if what it touched changed afterwards, it is not undone', () {
      expect(
        planUndo(before: snap(), after: snap(hp: 16, temp: 0), current: snap(hp: 10, temp: 0)),
        isA<UndoConflict>(),
      );
    });

    test('a later change to something else is kept', () {
      final plan = planUndo(
        before: snap(),
        after: snap(conditions: ['poisoned']),
        current: snap(hp: 12, conditions: ['blinded', 'poisoned']),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'conditions': [
          {'index': 'blinded'},
        ],
      });
    });

    test('removing a state is undone by putting it back with its note', () {
      final before = CombatSnapshot(
        hitPoints: 20,
        temporaryHitPoints: 0,
        deathSaveSuccesses: 0,
        deathSaveFailures: 0,
        exhaustionLevel: 0,
        conditions: const [CharacterCondition(index: 'poisoned', note: '1 hora')],
        concentratingOn: null,
      );
      final plan = planUndo(before: before, after: snap(temp: 0), current: snap(temp: 0));
      expect((plan as UndoWrite).patch.toJson(), {
        'conditions': [
          {'index': 'poisoned', 'note': '1 hora'},
        ],
      });
    });

    test('without changes there is nothing to undo', () {
      expect(planUndo(before: snap(), after: snap(), current: snap()), isA<UndoNothing>());
    });
  });
}
