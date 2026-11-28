import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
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

/// The count a segment of the attitude filter shows.
String? _filterCount(String segment) {
  final texts = find.descendant(of: find.byKey(Key('attitude-filter-$segment')), matching: find.byType(Text));
  return (texts.evaluate().first.widget as Text).data;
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
      expect(find.textContaining('Enemigo ·'), findsNWidgets(2));
      expect(_filterCount('enemy'), '2');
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
      expect(tester.widget<Text>(find.byKey(const Key('combatant-hp-jefe'))).data, '11/21');
      expect(tester.widget<Text>(find.byKey(const Key('combatant-hp-lobo'))).data, '1/11');
    });

    testWidgets('Siguiente turno marca de quién es el turno y la ronda', (tester) async {
      await _pumpEncounter(tester);
      expect(find.text('Primer turno'), findsOneWidget);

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
      // On a wide screen the window of the initiative starts the fight.
      expect(find.byKey(const Key('encounter-add-party')), findsNothing);
      expect(find.byKey(const Key('encounter-next')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('encounter-panel')),
          matching: find.byKey(const Key('encounter-start')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Empezar combate trae al grupo; Tirar iniciativa tira solo la de monstruos y PNJ', (tester) async {
      final repository = FakeEncounterRepository(
        party: [
          makeCharacterCombatant(id: 'mirela', name: 'Mirela'),
          makeCharacterCombatant(id: 'tor', characterId: 'ch2', name: 'Tor'),
        ],
      );
      await _pumpEncounter(tester, encounter: repository);

      await tester.tap(find.byKey(const Key('encounter-start')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-tor')), findsOneWidget);
      expect(find.byKey(const Key('encounter-start')), findsNothing);
      expect(find.textContaining('Faltan 2 iniciativas'), findsOneWidget);
    });

    testWidgets('Tirar iniciativa tira la de monstruos y PNJ; la de los jugadores se escribe', (tester) async {
      final repository = await _pumpEncounter(
        tester,
        encounter: FakeEncounterRepository(
          combatants: [
            makeCreatureCombatant(id: 'g1'),
            makeCharacterCombatant(id: 'ana', characterId: 'ch3', name: 'Ana', ownerUserId: null),
            makeCharacterCombatant(id: 'mirela', name: 'Mirela'),
            makeCharacterCombatant(id: 'tor', characterId: 'ch2', name: 'Tor'),
          ],
        ),
      );
      await tester.tap(find.byKey(const Key('encounter-roll')));
      await tester.pumpAndSettle();
      final byId = {for (final c in repository.combatants) c.id: c};
      expect(byId['g1']!.initiative, isNotNull);
      expect(byId['ana']!.initiative, isNotNull);
      // The players roll their own dice at the table.
      expect(byId['mirela']!.initiative, isNull);
      expect(byId['tor']!.initiative, isNull);

      await tester.tap(find.byKey(const Key('encounter-roll')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Faltan las iniciativas de 2 jugadores'), findsOneWidget);
    });

    testWidgets('T pasa el turno, Mayús+T vuelve, Mayús+I tira y Esc cierra la hoja', (tester) async {
      final repository = await _pumpEncounter(
        tester,
        encounter: FakeEncounterRepository(
          combatants: [
            makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
            makeCreatureCombatant(id: 'lobo', name: 'Lobo', index: 'wolf'),
          ],
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(repository.combatants.every((c) => c.initiative != null), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      final first = repository.activeId;
      expect(first, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      expect(repository.activeId, isNot(first));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(repository.activeId, first);

      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('encounter-dock')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('encounter-dock')), findsNothing);
    });

    testWidgets('las teclas no hacen nada mientras se escribe en el cambio de vida', (tester) async {
      final repository = await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hp-change-field')));
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(repository.activeId, isNull);
      expect(find.byKey(const Key('encounter-dock')), findsOneWidget);
    });

    testWidgets('Sacar del combate pide confirmación', (tester) async {
      await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('combatant-remove-lobo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-lobo')), findsOneWidget);

      await tester.tap(find.byKey(const Key('combatant-remove-lobo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sacar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-lobo')), findsNothing);
    });

    testWidgets('con varios elegidos, la tarjeta dice la vida de cada uno', (tester) async {
      await _pumpEncounter(tester);
      await tester.tap(find.byKey(const Key('combatant-row-jefe')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const Key('multi-hp-jefe'))).data, '14/21');
      expect(tester.widget<Text>(find.byKey(const Key('multi-hp-lobo'))).data, '4/11');
    });

    testWidgets('Terminar combate saca a los monstruos y deja al grupo sin iniciativa', (tester) async {
      final repository = FakeEncounterRepository(
        activeId: 'jefe',
        round: 4,
        combatants: [
          makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
          makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
        ],
      );
      await _pumpEncounter(tester, encounter: repository);

      await tester.tap(find.byKey(const Key('encounter-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('combatant-row-jefe')), findsNothing);
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
      expect(repository.combatants.single.initiative, isNull);
      expect(find.textContaining('Ronda 1'), findsOneWidget);
      expect(find.text('Primer turno'), findsOneWidget);
    });
  });

  group('Actitud', () {
    FakeEncounterRepository mixed() => FakeEncounterRepository(
      combatants: [
        makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17),
        makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
        makeCharacterCombatant(id: 'bo', characterId: 'ch2', name: 'Barquero', ownerUserId: null, initiative: 6, attitude: Attitude.neutral),
        makeCreatureCombatant(id: 'lobo', name: 'Lobo', index: 'wolf', initiative: 12),
      ],
    );

    testWidgets('se cambia desde la hoja y la fila toma el color y la palabra', (tester) async {
      final repository = await _pumpEncounter(tester, encounter: mixed());
      await tester.tap(find.byKey(const Key('combatant-row-lobo')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('attitude-ally-lobo')));
      await tester.pumpAndSettle();

      expect(repository.combatants.firstWhere((c) => c.id == 'lobo').attitude, Attitude.ally);
      expect(
        find.descendant(of: find.byKey(const Key('combatant-row-lobo')), matching: find.textContaining('Aliado')),
        findsOneWidget,
      );
    });

    testWidgets('los personajes de jugador siempre son aliados; el PNJ se cambia', (tester) async {
      await _pumpEncounter(tester, encounter: mixed());
      await tester.tap(find.byKey(const Key('combatant-row-mirela')));
      await tester.pumpAndSettle();
      final enemy = tester.widget<OutlinedButton>(
        find.descendant(of: find.byKey(const Key('attitude-enemy-mirela')), matching: find.byType(OutlinedButton)),
      );
      expect(enemy.onPressed, isNull);

      await tester.tap(find.byKey(const Key('combatant-row-bo')));
      await tester.pumpAndSettle();
      final npcEnemy = tester.widget<OutlinedButton>(
        find.descendant(of: find.byKey(const Key('attitude-enemy-bo')), matching: find.byType(OutlinedButton)),
      );
      expect(npcEnemy.onPressed, isNotNull);
    });

    testWidgets('el filtro cuenta cada actitud y deja ver solo una', (tester) async {
      await _pumpEncounter(tester, encounter: mixed());

      expect(_filterCount('all'), '4');
      expect(_filterCount('enemy'), '2');
      expect(_filterCount('ally'), '1');
      expect(_filterCount('neutral'), '1');

      await tester.tap(find.byKey(const Key('attitude-filter-enemy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-jefe')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-lobo')), findsOneWidget);
      expect(find.byKey(const Key('combatant-row-mirela')), findsNothing);

      await tester.tap(find.byKey(const Key('attitude-filter-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
    });
  });
}
