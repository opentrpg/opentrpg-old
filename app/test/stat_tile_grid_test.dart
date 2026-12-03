import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/stat_tiles.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_fakes.dart';

/// Loads the bundled faces instead of the square test font, so the text
/// takes its real room inside the tiles.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('SourceSans3', 'SourceSans3.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

/// Phase 42 review: the stat tiles keep a small fixed size. Three columns on
/// the phone; on the desktop detail pane the six abilities share one row.
void main() {
  setUpAll(_loadFonts);

  const abilities = ['str', 'dex', 'con', 'int', 'wis', 'cha'];
  Rect rect(WidgetTester tester, String key) => tester.getRect(find.byKey(Key(key)));

  test('columnas: al menos 3 y filas equilibradas', () {
    expect(StatTileGrid.columnsFor(6, 368), 3);
    expect(StatTileGrid.columnsFor(6, 568), 3); // room for 4: 3 + 3, never 4 + 2
    expect(StatTileGrid.columnsFor(6, 867), 6);
    expect(StatTileGrid.columnsFor(7, 867), 4);
    expect(StatTileGrid.columnsFor(3, 1368), 3);
    expect(StatTileGrid.columnsFor(12, 1368), 6);
  });

  test('una última fila corta se reparte: 9 en 5 + 4 o 3 × 3, nunca 6 + 3', () {
    expect(StatTileGrid.columnsFor(9, 368), 3); // the phone: 3 × 3
    expect(StatTileGrid.columnsFor(9, 568), 3); // room for 4: 3 × 3, never 4 + 4 + 1
    expect(StatTileGrid.columnsFor(9, 867), 5); // room for 6: 5 + 4
    expect(StatTileGrid.columnsFor(9, 1368), 5);
    expect(StatTileGrid.columnsFor(8, 867), 4); // 4 + 4, never 6 + 2
    expect(StatTileGrid.columnsFor(11, 867), 6); // 6 + 5
    // No last row of 1 or 2 under fuller ones, even with fewer columns.
    expect(StatTileGrid.columnsFor(10, 368), 2);
    expect(StatTileGrid.columnsFor(7, 568), 4); // 4 + 3
    for (final width in [368.0, 568.0, 867.0, 1368.0]) {
      for (final count in [3, 6, 8, 9, 10, 12]) {
        final columns = StatTileGrid.columnsFor(count, width);
        expect(StatTileGrid.strandsShortRow(count, columns), isFalse, reason: '$count en $width');
      }
    }
  });

  testWidgets('a 400 dp, 3 columnas de fichas iguales', (tester) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(400, 860),
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [makeCharacterJson()])),
      overrides: [fakeImageLoaderOverride()],
    );
    final tops = {for (final a in abilities) rect(tester, 'ability-$a').top};
    expect(tops.length, 2);
    final first = rect(tester, 'ability-str');
    expect(first.width, closeTo((368 - 16) / 3, 0.5));
    expect(first.height, StatTileGrid.tileHeight);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a 1400 dp en el panel de detalle, las 6 en una fila y pequeñas', (tester) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/characters',
      size: const Size(1400, 900),
      fakes: AppFakes(
        characters: FakeCharactersRepository(
          isDm: true,
          characters: [makeCharacterJson(status: 'Active')],
        ),
      ),
      overrides: [fakeImageLoaderOverride()],
    );
    await tester.tap(find.byKey(const Key('character-ch1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-pane')), findsOneWidget);

    final tops = {for (final a in abilities) rect(tester, 'ability-$a').top};
    expect(tops.length, 1);
    for (final a in abilities) {
      final r = rect(tester, 'ability-$a');
      expect(r.width, lessThanOrEqualTo(StatTileGrid.maxTileWidth));
      expect(r.height, StatTileGrid.tileHeight);
    }
    // Combat and the state of the moment, nine tiles, in 5 + 4 as wide as
    // the abilities: no short row of 3 under 6.
    const combat = [
      'tile-armor-class',
      'tile-initiative',
      'tile-speed',
      'tile-hp',
      'tile-passive-perception',
      'tile-proficiency',
      'tile-hp-current',
      'tile-temp-hp',
      'tile-inspiration',
    ];
    final rows = <double, int>{};
    for (final k in combat) {
      final r = rect(tester, k);
      rows[r.top] = (rows[r.top] ?? 0) + 1;
      expect(r.width, closeTo(rect(tester, 'ability-str').width, 0.01), reason: k);
    }
    expect(rows.values.toList(), [5, 4]);
    expect(rect(tester, 'tile-proficiency').left, rect(tester, 'ability-str').left);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a 400 dp, combate y estado en 3 × 3', (tester) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(400, 1600),
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [makeCharacterJson()])),
      overrides: [fakeImageLoaderOverride()],
    );
    final grid = find.byKey(const Key('combat-grid'));
    final tiles = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> && key.value.startsWith('tile-');
      }),
    );
    final rows = <double, int>{};
    for (final element in tiles.evaluate()) {
      final top = tester.getRect(find.byWidget(element.widget)).top;
      rows[top] = (rows[top] ?? 0) + 1;
    }
    expect(rows.values.toList(), [3, 3, 3]);
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(400, 2000), const Size(1400, 2000)]) {
    testWidgets('a 1.3x y ${size.width.round()} dp ninguna ficha se desborda', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        size: size,
        fakes: AppFakes(characters: FakeCharactersRepository(characters: [makeCharacterJson()])),
        overrides: [fakeImageLoaderOverride()],
      );
      expect(rect(tester, 'tile-armor-class').height, greaterThan(StatTileGrid.tileHeight));
      expect(tester.takeException(), isNull);
    });
  }
}
