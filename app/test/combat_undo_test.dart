import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show Condition;
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_undo.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

/// "Deshacer" after Daño, Curar, the temporary hit points and the states: a
/// message of 5 s says what happened, and its action puts the previous state
/// back with a single write, without overwriting a later change.

CombatSnapshot _snap({
  int hp = 20,
  int temp = 3,
  int successes = 0,
  int failures = 0,
  int exhaustion = 0,
  List<String> conditions = const [],
  String? concentration,
}) => CombatSnapshot(
  hitPoints: hp,
  temporaryHitPoints: temp,
  deathSaveSuccesses: successes,
  deathSaveFailures: failures,
  exhaustionLevel: exhaustion,
  conditions: [for (final c in conditions) CharacterCondition(index: c)],
  concentratingOn: concentration,
);

Future<FakeCharactersRepository> _pump(WidgetTester tester, {Map<String, dynamic>? json}) async {
  final characters = FakeCharactersRepository(
    characters: [json ?? makeCharacterJson(status: 'Active', combat: makeCombatJson())],
  );
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    fakes: AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        conditionList: const [
          Condition(index: 'poisoned', name: 'Poisoned'),
          Condition(index: 'blinded', name: 'Blinded'),
          Condition(index: 'exhaustion', name: 'Exhaustion'),
        ],
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('tab-combat')));
  await tester.pumpAndSettle();
  return characters;
}

String _hp(WidgetTester tester) => '${_sheet(tester).hitPointsCurrent}';

Future<void> _damage(WidgetTester tester, int amount) async {
  await tester.enterText(find.byKey(const Key('hp-amount')), '$amount');
  await tester.tap(find.byKey(const Key('hp-minus')));
  await tester.pumpAndSettle();
}

Future<void> _undo(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('combat-undo')));
  await tester.pumpAndSettle();
}

/// What the server holds now, read back through the sheet.
CharacterDetail _sheet(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byKey(const Key('combat-view'))))
        .read(characterControllerProvider('ch1'))
        .requireValue;

void main() {
  group('planUndo', () {
    test('un daño vuelve a sus PG y temporales', () {
      final plan = planUndo(
        before: _snap(),
        after: _snap(hp: 16, temp: 0),
        current: _snap(hp: 16, temp: 0),
      );
      final patch = (plan as UndoWrite).patch;
      expect(patch.toJson(), {'hitPointsCurrent': 20, 'temporaryHitPoints': 3});
    });

    test('un daño que terminó la concentración la devuelve en la misma escritura', () {
      final plan = planUndo(
        before: _snap(hp: 5, temp: 0, concentration: 'bless', conditions: ['concentration']),
        after: _snap(hp: 0, temp: 0),
        current: _snap(hp: 0, temp: 0),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'hitPointsCurrent': 5,
        'conditions': [
          {'index': 'concentration'},
        ],
        'concentratingOnSpellIndex': 'bless',
      });
    });

    test('una curación que levantó de 0 PG devuelve las salvaciones de muerte', () {
      final plan = planUndo(
        before: _snap(hp: 0, temp: 0, successes: 1, failures: 2),
        after: _snap(hp: 4, temp: 0),
        current: _snap(hp: 4, temp: 0),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'hitPointsCurrent': 0,
        'deathSaveSuccesses': 1,
        'deathSaveFailures': 2,
      });
    });

    test('si lo que tocó cambió después, no se deshace', () {
      expect(
        planUndo(before: _snap(), after: _snap(hp: 16, temp: 0), current: _snap(hp: 10, temp: 0)),
        isA<UndoConflict>(),
      );
    });

    test('un cambio posterior de otra cosa se conserva', () {
      final plan = planUndo(
        before: _snap(),
        after: _snap(conditions: ['poisoned']),
        current: _snap(hp: 12, conditions: ['blinded', 'poisoned']),
      );
      expect((plan as UndoWrite).patch.toJson(), {
        'conditions': [
          {'index': 'blinded'},
        ],
      });
    });

    test('quitar un estado se deshace devolviéndolo con su nota', () {
      final before = CombatSnapshot(
        hitPoints: 20,
        temporaryHitPoints: 0,
        deathSaveSuccesses: 0,
        deathSaveFailures: 0,
        exhaustionLevel: 0,
        conditions: const [CharacterCondition(index: 'poisoned', note: '1 hora')],
        concentratingOn: null,
      );
      final plan = planUndo(before: before, after: _snap(temp: 0), current: _snap(temp: 0));
      expect((plan as UndoWrite).patch.toJson(), {
        'conditions': [
          {'index': 'poisoned', 'note': '1 hora'},
        ],
      });
    });

    test('sin cambios no hay nada que deshacer', () {
      expect(planUndo(before: _snap(), after: _snap(), current: _snap()), isA<UndoNothing>());
    });
  });

  group('en la hoja', () {
    testWidgets('Daño avisa durante 5 s y Deshacer lo restaura con una escritura', (tester) async {
      final repo = await _pump(tester);
      expect(_hp(tester), '20');

      await _damage(tester, 7);
      expect(_hp(tester), '16');
      expect(find.text('−7 PG a Thorin'), findsOneWidget);
      final snack = tester.widget<SnackBar>(find.byKey(const Key('combat-undo-message')));
      expect(snack.duration, const Duration(seconds: 5));
      expect(snack.persist, isFalse);
      expect(repo.combatPatches, isEmpty);

      await _undo(tester);
      expect(_hp(tester), '20');
      expect(_sheet(tester).temporaryHitPoints, 3);
      expect(repo.combatPatches, hasLength(1));
      expect(repo.combatPatches.single.toJson(), {'hitPointsCurrent': 20, 'temporaryHitPoints': 3});
      expect(find.text('Deshecho: −7 PG a Thorin.'), findsOneWidget);
    });

    testWidgets('el aviso se va solo a los 5 s', (tester) async {
      await _pump(tester);
      await _damage(tester, 2);
      expect(find.byKey(const Key('combat-undo-message')), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(find.byKey(const Key('combat-undo-message')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combat-undo-message')), findsNothing);
    });

    testWidgets('Curar dice lo que sube y se deshace', (tester) async {
      final repo = await _pump(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '5');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(_hp(tester), '25');
      expect(find.text('+5 PG a Thorin'), findsOneWidget);

      await _undo(tester);
      expect(_hp(tester), '20');
      expect(repo.combatPatches.last.toJson(), {'hitPointsCurrent': 20});
    });

    testWidgets('deshacer después de otro cambio no pisa el más reciente', (tester) async {
      final repo = await _pump(tester);
      await _damage(tester, 7);
      // Someone else changes the hit points meanwhile (a real-time event).
      await repo.patchCombat('ch1', const CombatPatch(hitPointsCurrent: 9));
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('combat-view'))),
      );
      await container.read(characterControllerProvider('ch1').notifier).reload();
      await tester.pumpAndSettle();
      expect(_hp(tester), '9');
      final writes = repo.combatPatches.length;

      await _undo(tester);
      expect(_hp(tester), '9');
      expect(repo.combatPatches, hasLength(writes));
      expect(find.text(changedSinceMessage('Thorin')), findsOneWidget);
    });

    testWidgets('cada aviso deshace solo su cambio', (tester) async {
      final repo = await _pump(tester);
      await _damage(tester, 7);
      await tester.enterText(find.byKey(const Key('hp-amount')), '2');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(_hp(tester), '18');

      await _undo(tester);
      expect(_hp(tester), '16');
      expect(repo.combatPatches.last.toJson(), {'hitPointsCurrent': 16});
    });

    testWidgets('añadir un estado se deshace', (tester) async {
      final repo = await _pump(tester);
      await tester.tap(find.byKey(const Key('states-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Envenenado').last);
      await tester.pumpAndSettle();
      expect(find.text('Envenenado añadido'), findsOneWidget);
      expect(_sheet(tester).conditions.map((c) => c.index), ['poisoned']);

      await _undo(tester);
      expect(_sheet(tester).conditions, isEmpty);
      expect(repo.combatPatches.last.toJson(), {'conditions': <Object>[]});
    });

    testWidgets('quitar el agotamiento se deshace', (tester) async {
      final repo = await _pump(tester);
      await openCombatSection(tester, 'status');
      await tester.tap(find.byKey(const Key('condition-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-condition-exhaustion')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exhaustion-level-2')));
      await tester.pumpAndSettle();
      expect(_sheet(tester).exhaustionLevel, 2);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('condition-exhaustion')),
          matching: find.byTooltip('Quitar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_sheet(tester).exhaustionLevel, 0);
      expect(find.text('Agotamiento quitado'), findsOneWidget);

      await _undo(tester);
      expect(_sheet(tester).exhaustionLevel, 2);
      expect(repo.combatPatches.last.toJson(), {'exhaustionLevel': 2});
    });
  });
}
