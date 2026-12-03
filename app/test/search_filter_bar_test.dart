import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/search_filter_bar.dart';
import 'package:opentrpg_core/core/ui/text_fold.dart';

typedef _Thing = ({String name, String kind});

const _things = <_Thing>[
  (name: 'Poción de curación', kind: 'potion'),
  (name: 'Pocion de fuego', kind: 'potion'),
  (name: 'Espada larga', kind: 'weapon'),
  (name: 'Escudo', kind: 'armor'),
];

final _filters = [
  for (final kind in ['potion', 'weapon', 'armor'])
    ListFilter<_Thing>(id: kind, label: kind, matches: (t) => t.kind == kind),
];

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  ListQuery _query = const ListQuery();

  @override
  Widget build(BuildContext context) {
    final shown = applyListQuery(_things, _query, textOf: (t) => t.name, filters: _filters);
    return ListView(
      children: [
        SearchFilterBar<_Thing>(
          keyPrefix: 'things',
          items: _things,
          textOf: (t) => t.name,
          filters: _filters,
          query: _query,
          onChanged: (q) => setState(() => _query = q),
        ),
        for (final t in shown) Text(t.name, key: Key('row-${t.name}')),
      ],
    );
  }
}

Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.dark(),
    home: const Scaffold(body: _Host()),
  ),
);

Finder _rows() => find.byWidgetPredicate(
  (w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('row-'),
);

void main() {
  test('foldText drops case and accents', () {
    expect(foldText('ÁRBOL Ñandú Pocíon'), 'arbol nandu pocion');
    expect(foldedContains('Poción de curación', 'POCION'), isTrue);
    expect(foldedContains('Espada', 'pocion'), isFalse);
    expect(foldedContains('Espada', '  '), isTrue);
  });

  testWidgets('chips count the matches of each filter and the search', (tester) async {
    await _pump(tester);
    expect(find.text('Search 4 entries'), findsOneWidget);
    expect(find.text('All 4'), findsOneWidget);
    expect(find.text('potion 2'), findsOneWidget);
    expect(find.text('weapon 1'), findsOneWidget);
    expect(_rows(), findsNWidgets(4));

    await tester.enterText(find.byKey(const Key('things-search')), 'POCIÓN');
    await tester.pump();
    expect(find.text('All 2'), findsOneWidget);
    expect(find.text('potion 2'), findsOneWidget);
    expect(find.text('weapon 0'), findsOneWidget);
    expect(_rows(), findsNWidgets(2));
  });

  testWidgets('a chip filters the list and a second tap clears it', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('things-filter-weapon')));
    await tester.pump();
    expect(_rows(), findsOneWidget);
    expect(find.byKey(const Key('row-Espada larga')), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.byKey(const Key('things-filter-weapon'))).selected,
      isTrue,
    );

    await tester.tap(find.byKey(const Key('things-filter-weapon')));
    await tester.pump();
    expect(_rows(), findsNWidgets(4));
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('things-filter-all'))).selected, isTrue);
  });
}
