import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';
import 'package:opentrpg_dnd5e/encounter/hp_change.dart';

import 'helpers/app_pump.dart';
import 'helpers/encounter_fakes.dart';

const _wide = Size(1400, 900);

Future<FakeEncounterRepository> _pumpEncounter(
  WidgetTester tester, {
  FakeEncounterRepository? encounter,
  Size size = _wide,
}) async {
  final repository =
      encounter ??
      FakeEncounterRepository(
        combatants: [
          makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17, hitPointsMax: 21, hitPointsCurrent: 14),
          makeCreatureCombatant(id: 'lobo', name: 'Lobo', index: 'wolf', initiative: 12, hitPointsMax: 11, hitPointsCurrent: 4),
        ],
      );
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/encounter',
    size: size,
    overrides: [encounterRepositoryProvider.overrideWithValue(repository)],
  );
  return repository;
}

void main() {
  group('Cambio de vida', () {
    test('"-7" es daño, "+5" curación y "t8" temporales', () {
      expect(parseHpEntry('-7'), const HpEntry(HpChangeKind.damage, 7));
      expect(parseHpEntry('−7'), const HpEntry(HpChangeKind.damage, 7));
      expect(parseHpEntry('+5'), const HpEntry(HpChangeKind.heal, 5));
      expect(parseHpEntry('t8'), const HpEntry(HpChangeKind.temporary, 8));
      expect(parseHpEntry(' T + 8 '), const HpEntry(HpChangeKind.temporary, 8));
    });

    test('un número sin signo toma el botón; sin botón no vale', () {
      expect(parseHpEntry('7'), isNull);
      expect(parseHpEntry('7', fallback: HpChangeKind.heal), const HpEntry(HpChangeKind.heal, 7));
      expect(parseHpEntry('-7', fallback: HpChangeKind.heal), const HpEntry(HpChangeKind.heal, 7));
      expect(parseHpEntry('0', fallback: HpChangeKind.damage), isNull);
      expect(parseHpEntry('1000', fallback: HpChangeKind.damage), isNull);
      expect(parseHpEntry('abc'), isNull);
    });

    test('reglas 5e: el daño gasta primero la temporal, no baja de 0 ni pasa del máximo', () {
      const damage = HpEntry(HpChangeKind.damage, 7);
      expect(applyHpEntry(current: 10, temporary: 5, max: 16, entry: damage), (current: 8, temporary: 0));
      expect(applyHpEntry(current: 3, temporary: 0, max: 16, entry: damage), (current: 0, temporary: 0));
      expect(
        applyHpEntry(current: 10, temporary: 3, max: 16, entry: const HpEntry(HpChangeKind.heal, 50)),
        (current: 16, temporary: 3),
      );
      expect(
        applyHpEntry(current: 10, temporary: 5, max: 16, entry: const HpEntry(HpChangeKind.temporary, 3)),
        (current: 10, temporary: 5),
      );
      expect(
        applyHpEntry(current: 10, temporary: 5, max: 16, entry: const HpEntry(HpChangeKind.temporary, 8)),
        (current: 10, temporary: 8),
      );
    });
  });

  group('Pantalla de combate', () {
    testWidgets('lista por iniciativa con actitud, tipo y PG', (tester) async {
      await _pumpEncounter(tester);

      final jefe = tester.getTopLeft(find.byKey(const Key('combatant-row-jefe')));
      final lobo = tester.getTopLeft(find.byKey(const Key('combatant-row-lobo')));
      expect(jefe.dy, lessThan(lobo.dy));
      expect(find.byKey(const Key('combatant-hp-jefe')), findsOneWidget);
      expect(find.text('14/21'), findsOneWidget);
      expect(find.textContaining('Enemigo'), findsNWidgets(2));
      expect(find.text('JG'), findsOneWidget);
    });

    testWidgets('elegir un combatiente abre su hoja; "-7" y Enter aplica el daño y se deshace', (tester) async {
      final repository = await _pumpEncounter(tester);

      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sheet-name-jefe')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('hp-change-field')), '-7');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.single.single.delta, -7);
      expect(find.text('7/21'), findsOneWidget);
      expect(find.byKey(const Key('hp-last-change')), findsOneWidget);

      await tester.tap(find.byKey(const Key('hp-undo')));
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.last.single.setCurrent, 14);
      expect(find.text('14/21'), findsOneWidget);
      expect(find.byKey(const Key('hp-last-change')), findsNothing);
    });

    testWidgets('un número sin signo pide un botón; Temporal se queda con el mayor', (tester) async {
      final repository = await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('hp-change-field')), '5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.hitPointCalls, isEmpty);
      expect(find.textContaining('-7 para daño'), findsOneWidget);

      await tester.tap(find.byKey(const Key('hp-temporary')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('hp-change-field')), '3');
      await tester.tap(find.byKey(const Key('hp-temporary')));
      await tester.pumpAndSettle();

      expect(find.text('+5 temp'), findsOneWidget);
      expect(find.byKey(const Key('sheet-temp-lobo')), findsOneWidget);
    });

    testWidgets('a 0 PG el monstruo queda marcado como muerto', (tester) async {
      await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('hp-change-field')), '-99');
      await tester.tap(find.byKey(const Key('hp-damage')));
      await tester.pumpAndSettle();

      expect(find.text('0/11'), findsOneWidget);
      expect(find.byKey(const Key('combatant-down-lobo')), findsOneWidget);
    });

    testWidgets('Ctrl + clic elige varios y el daño va a todos de una vez', (tester) async {
      final repository = await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.text('Cambio de vida para 2 combatientes'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('hp-change-field')), '-3');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(repository.hitPointCalls.single.map((c) => c.combatantId), ['jefe', 'lobo']);
      expect(find.text('11/21'), findsOneWidget);
      expect(find.text('1/11'), findsOneWidget);
    });

    testWidgets('Siguiente turno marca de quién es el turno y la ronda', (tester) async {
      await _pumpEncounter(tester);
      expect(find.text('Empezar'), findsOneWidget);

      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ronda 1'), findsOneWidget);
      expect(find.text('Jefe goblin'), findsWidgets);

      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ronda 2'), findsOneWidget);
    });

    testWidgets('sin combatientes invita a añadir', (tester) async {
      await _pumpEncounter(tester, encounter: FakeEncounterRepository());

      expect(find.text('Nadie en combate'), findsOneWidget);
      expect(find.byKey(const Key('encounter-add-creature')), findsOneWidget);
      expect(find.byKey(const Key('encounter-next')), findsNothing);
    });
  });
}
