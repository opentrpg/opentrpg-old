import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show sheetListBottomPadding;

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';

/// The dice button sits in its dock under the sub-tabs of "Detalle" (it only
/// floats over them on a short screen): every list ends with the padding of
/// the sheet, and above the button.

Map<String, dynamic> _character() => makeCharacterJson()
  ..['features'] = [
    for (var level = 1; level <= 9; level++)
      {
        'index': 'ejemplo-rasgo-$level',
        'name': 'Rasgo de ejemplo $level',
        'classIndex': 'fighter',
        'className': 'Guerrero',
        'level': level,
        'requirements': [
          {'label': 'Nivel $level de Guerrero', 'state': level <= 3 ? 'met' : 'unmet'},
        ],
      },
  ];

void main() {
  testWidgets('en Rasgos la última entrada queda por encima del botón de dados', (tester) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [_character()])),
    );
    await openDetailTab(tester, 'tab-traits');
    final list = find.descendant(
      of: find.byKey(const Key('sheet-tab-list')),
      matching: find.byType(Scrollable),
    );
    await tester.drag(list.first, const Offset(0, -5000));
    await tester.pumpAndSettle();

    final last = find.byKey(const Key('sheet-feats'));
    final entry = last.evaluate().isNotEmpty
        ? last
        : find.byKey(const Key('sheet-feature-ejemplo-rasgo-9'));
    final fab = tester.getRect(find.byKey(const Key('dice-fab')));
    expect(tester.getRect(entry).bottom, lessThanOrEqualTo(fab.top));
  });

  for (final tab in [
    'tab-summary',
    'tab-skills',
    'tab-traits',
    'tab-spells',
    'tab-inventory',
    'tab-notes',
  ]) {
    testWidgets('la lista de $tab acaba por encima del botón de dados', (tester) async {
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(characters: FakeCharactersRepository(characters: [_character()])),
      );
      await openDetailTab(tester, tab);
      final lists = find.descendant(
        of: find.byType(TabBarView),
        matching: find.byWidgetPredicate(
          (w) => w is ListView && w.scrollDirection == Axis.vertical,
        ),
      );
      expect(lists, findsWidgets, reason: tab);
      final outer = tester.widget<ListView>(lists.first);
      expect(
        outer.padding!.resolve(TextDirection.ltr).bottom,
        sheetListBottomPadding(tester.element(lists.first)),
      );
      final fab = tester.getRect(find.byKey(const Key('dice-fab')));
      expect(tester.getRect(lists.first).bottom, lessThanOrEqualTo(fab.top));
    });
  }

  testWidgets('a 1.3x en 400 dp las características de Resumen no desbordan', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(400, 860),
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [_character()])),
    );
    await openDetailTab(tester, 'tab-summary');
    expect(find.byKey(const Key('ability-str')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
