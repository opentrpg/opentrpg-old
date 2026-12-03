import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'class_panels_fixtures.dart';

void main() {
  testWidgets('sorcerer: the table of their subclass opens and looks up the result (phase 22)', (
    tester,
  ) async {
    final repo = FakeCharactersRepository(
      characters: [
        makeCharacterJson(
          status: 'Active',
          classes: [
            {
              'classIndex': 'sorcerer',
              'className': 'sorcerer',
              'subclassIndex': 'pack-chispa',
              'level': 1,
            },
          ],
          combat: makeCombatJson(),
        ),
      ],
    );
    final catalog = FakeCatalogRepository(
      rollTableList: const [
        RollTable(
          key: 'surge-example',
          name: 'Oleada de magia salvaje',
          dice: 'd100',
          classIndex: 'sorcerer',
          subclassIndex: 'pack-chispa',
          entries: [
            RollTableEntry(from: 1, to: 50, text: 'Efecto ficticio bajo.'),
            RollTableEntry(from: 51, to: 100, text: 'Efecto ficticio alto.'),
          ],
        ),
        RollTable(key: 'otra', name: 'Otra subclase', dice: 'd4', subclassIndex: 'otra'),
      ],
    );
    await pumpClassPanels(tester, characters: repo, catalog: catalog);
    await openCombatSection(tester, 'more');
    expect(find.byKey(const Key('roll-table-open-otra')), findsNothing);

    await tapClassPanels(tester, 'roll-table-open-surge-example');
    await tester.enterText(find.byKey(const Key('roll-table-input')), '00');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('roll-table-result')),
        matching: find.text('Efecto ficticio alto.'),
      ),
      findsOneWidget,
    );

    await tapClassPanels(tester, 'roll-table-dice');
    expect(
      tester.widget<TextField>(find.byKey(const Key('roll-table-input'))).controller!.text,
      '5',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('roll-table-result')),
        matching: find.text('Efecto ficticio bajo.'),
      ),
      findsOneWidget,
    );
  });
  testWidgets('warlock: pact slots are spent and invocations are listed from the features', (
    tester,
  ) async {
    final repo = repoClassPanels('warlock', 5, pactSlots: {'level': 3, 'max': 2, 'used': 0});
    final catalog = FakeCatalogRepository(
      classDetails: {
        'warlock': const ClassDetail(
          index: 'warlock',
          name: 'Warlock',
          levels: [
            ClassLevel(
              level: 2,
              features: [
                Feature(
                  index: 'eldritch-invocations',
                  name: 'Eldritch Invocations',
                  description: ['You learn two eldritch invocations.'],
                ),
              ],
            ),
          ],
        ),
      },
    );
    await pumpClassPanels(tester, characters: repo, catalog: catalog);
    await openCombatSection(tester, 'spells');
    final pact = find.byKey(const Key('combat-pact-slots'));
    expect(find.descendant(of: pact, matching: find.text('Pacto (niv. 3)')), findsOneWidget);
    expect(find.descendant(of: pact, matching: find.text('2 / 2')), findsOneWidget);
    await tapClassPanels(tester, 'combat-pact-slots-pips');
    expect(repo.slotSpends, [(level: 0, amount: 1)]);

    await openCombatSection(tester, 'more');
    expect(textClassPanels(tester, 'warlock-invocations-known'), 'Conocidas: 3');
    expect(find.byKey(const Key('warlock-invocation-eldritch-invocations')), findsOneWidget);
  });
  testWidgets('ranger: the hunter mark sets concentration', (tester) async {
    final repo = repoClassPanels('ranger', 6);
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'ranger-hunters-mark');
    expect(repo.concentrationCalls, ['hunters-mark']);
    expect(textClassPanels(tester, 'states-summary'), startsWith('Concentración: '));
    expect(find.text('Marca del cazador (activa)'), findsOneWidget);
    await tapClassPanels(tester, 'ranger-hunters-mark-critical');
    expect(find.text('Tirar 2d6'), findsOneWidget);
    expect(enabledClassPanels(tester, 'ranger-hunters-mark'), isFalse);

    await openCombatSection(tester, 'more');
    expect(find.text('Enemigo predilecto (2)'), findsOneWidget);
    expect(find.text('Explorador natural (2)'), findsOneWidget);
  });
}
