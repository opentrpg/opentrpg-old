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
    // The three tiles of the state grid line up with those above them.
    expect(rect(tester, 'tile-hp-current').width, rect(tester, 'ability-str').width);
    expect(rect(tester, 'tile-hp-current').left, rect(tester, 'ability-str').left);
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
