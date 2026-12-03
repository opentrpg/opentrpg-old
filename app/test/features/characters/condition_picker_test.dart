import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show Condition;
import 'package:opentrpg_dnd5e/characters/domain/character_format.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/vitals_section.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import '../../helpers/catalog_fakes.dart';

const _srdConditions = [
  'blinded',
  'charmed',
  'deafened',
  'exhaustion',
  'frightened',
  'grappled',
  'incapacitated',
  'invisible',
  'paralyzed',
  'petrified',
  'poisoned',
  'prone',
  'restrained',
  'stunned',
  'unconscious',
  'concentration',
];

String _title(String index) => index[0].toUpperCase() + index.substring(1);

Future<void> _pump(WidgetTester tester, List<Condition?> picked) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final catalog = FakeCatalogRepository(
    conditionList: [
      for (final index in _srdConditions)
        Condition(index: index, name: _title(index), description: ['Rules of ${_title(index)}.']),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [catalogRepositoryProvider.overrideWithValue(catalog)],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open-picker'),
              onPressed: () async => picked.add(await showConditionPicker(context, taken: {})),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open-picker')));
  await tester.pumpAndSettle();
}

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  testWidgets('on a phone it lists every condition of the catalog', (tester) async {
    final picked = <Condition?>[];
    await _pump(tester, picked);

    final list = find.descendant(
      of: find.byKey(const Key('condition-picker-list')),
      matching: find.byType(Scrollable),
    );
    final ordered = [..._srdConditions]
      ..sort(
        (a, b) => foldForSort(conditionTitle(l, a)).compareTo(foldForSort(conditionTitle(l, b))),
      );
    for (final index in ordered) {
      final row = find.byKey(Key('pick-condition-$index'));
      await tester.scrollUntilVisible(row, 100, scrollable: list);
      expect(row, findsOneWidget, reason: index);
      expect(find.byKey(Key('condition-info-$index')), findsOneWidget, reason: index);
      if (index == 'concentration') expect(find.text('Concentración'), findsOneWidget);
    }
    expect(find.byKey(const Key('condition-picker')), findsOneWidget);
    expect(picked, isEmpty);
  });

  testWidgets('on a phone the last SRD condition is reachable and can be picked', (tester) async {
    final picked = <Condition?>[];
    await _pump(tester, picked);

    final last = find.byKey(const Key('pick-condition-unconscious'));
    await tester.scrollUntilVisible(
      last,
      100,
      scrollable: find.descendant(
        of: find.byKey(const Key('condition-picker-list')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(last);
    await tester.pumpAndSettle();

    expect(picked.single?.index, 'unconscious');
    expect(find.byKey(const Key('condition-picker')), findsNothing);
  });

  testWidgets('the info button shows the condition without closing the picker', (tester) async {
    final picked = <Condition?>[];
    await _pump(tester, picked);

    await tester.tap(find.byKey(const Key('condition-info-blinded')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('condition-sheet')), findsOneWidget);
    expect(find.text('Rules of Blinded.'), findsOneWidget);

    Navigator.of(tester.element(find.byKey(const Key('condition-sheet')))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('condition-picker')), findsOneWidget);
    expect(picked, isEmpty);
  });
}
