import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/features/characters/ui/character_page.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/lore/ui/lore_entry_page.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_fakes.dart';

/// Phase 42: the core layout follows the window. A bottom bar on phones
/// (400 dp), a rail from 840 dp (900) and, from 1200 dp (1400), the list and
/// the detail side by side in the campaign views.
void main() {
  const phone = Size(400, 860);
  const tablet = Size(900, 1200);
  const desktop = Size(1400, 900);

  group('barra de la app', () {
    testWidgets('a 400 dp, barra inferior y sin rail', (tester) async {
      await pumpRealApp(tester, location: '/', size: phone);
      expect(find.byKey(const Key('app-nav-bar')), findsOneWidget);
      expect(find.byKey(const Key('app-nav-rail')), findsNothing);
    });

    testWidgets('a 900 dp, rail con los mismos destinos', (tester) async {
      final router = await pumpRealApp(tester, location: '/', size: tablet);
      expect(find.byKey(const Key('app-nav-rail')), findsOneWidget);
      expect(find.byKey(const Key('app-nav-bar')), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-dice')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/dice');
    });

    testWidgets('a 1400 dp la campaña del DM también usa el rail', (tester) async {
      await pumpRealApp(tester, location: '/campaigns/c1', size: desktop);
      expect(find.byKey(const Key('campaign-mode-rail')), findsOneWidget);
      expect(find.byKey(const Key('campaign-mode-bar')), findsNothing);
      expect(find.byKey(const Key('nav-dm')), findsOneWidget);
    });

    testWidgets('a 400 dp la campaña conserva la barra inferior', (tester) async {
      await pumpRealApp(tester, location: '/campaigns/c1', size: phone);
      expect(find.byKey(const Key('campaign-mode-bar')), findsOneWidget);
      expect(find.byKey(const Key('campaign-mode-rail')), findsNothing);
    });
  });

  group('dos paneles', () {
    AppFakes fakes() => AppFakes(
      characters: FakeCharactersRepository(
        isDm: true,
        characters: [
          makeCharacterJson(status: 'Active'),
          makeCharacterJson(id: 'ch2', name: 'Elara', status: 'Active', ownerUserId: 'p2'),
        ],
      ),
    );

    testWidgets('a 1400 dp la hoja se abre junto a la lista de personajes', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/characters',
        size: desktop,
        fakes: fakes(),
        overrides: [fakeImageLoaderOverride()],
      );
      expect(find.byKey(const Key('two-panes')), findsOneWidget);
      expect(find.byKey(const Key('detail-pane-empty')), findsOneWidget);

      await tester.tap(find.byKey(const Key('character-ch2')));
      await tester.pumpAndSettle();
      // The list stays and the sheet opens beside it, without leaving the view.
      expect(locationOf(router), '/campaigns/c1/characters');
      expect(find.byKey(const Key('character-ch1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('detail-pane')),
          matching: find.byType(CharacterPage),
        ),
        findsOneWidget,
      );
    });

    testWidgets('en el panel de detalle las pestañas van al inicio y sin identidad repetida', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/characters',
        size: desktop,
        fakes: fakes(),
        overrides: [fakeImageLoaderOverride()],
      );
      await tester.tap(find.byKey(const Key('character-ch1')));
      await tester.pumpAndSettle();
      final tabs = tester.widget<TabBar>(find.byKey(const Key('character-tabs')));
      expect(tabs.isScrollable, isTrue);
      expect(tabs.tabAlignment, TabAlignment.start);
      // The identity stays in the header, not again beside the portrait.
      expect(find.byKey(const Key('character-compact-subtitle')), findsOneWidget);
      expect(find.byKey(const Key('character-subtitle')), findsNothing);
      expect(find.byKey(const Key('character-avatar-ring')), findsOneWidget);
    });

    testWidgets('en el teléfono la hoja no cambia: pestañas a todo el ancho e identidad', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        size: phone,
        fakes: fakes(),
        overrides: [fakeImageLoaderOverride()],
      );
      final tabs = tester.widget<TabBar>(find.byKey(const Key('character-tabs')));
      expect(tabs.isScrollable, isFalse);
      expect(tabs.tabAlignment, isNull);
      expect(find.byKey(const Key('character-subtitle')), findsOneWidget);
    });

    testWidgets('a 900 dp abrir un personaje lleva a su hoja', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/characters',
        size: tablet,
        fakes: fakes(),
        overrides: [fakeImageLoaderOverride()],
      );
      expect(find.byKey(const Key('two-panes')), findsNothing);
      await tester.tap(find.byKey(const Key('character-ch2')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/characters/ch2');
    });

    testWidgets('a 1400 dp el lore y los mapas también tienen dos paneles', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/general/lore',
        size: desktop,
        overrides: [
          fakeImageLoaderOverride(),
          loreRepositoryProvider.overrideWithValue(
            FakeLoreRepository(
              isDm: true,
              entries: [makeLore(id: 'l1', title: 'Valle del Norte')],
            ),
          ),
        ],
      );
      expect(find.byKey(const Key('two-panes')), findsOneWidget);
      await tester.tap(find.byKey(const Key('lore-l1')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('detail-pane')),
          matching: find.byType(LoreEntryPage),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a 1400 dp el mapa se abre junto a la lista con "Pantalla completa"', (
      tester,
    ) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/general/maps',
        size: desktop,
        overrides: [
          fakeImageLoaderOverride(),
          mapsRepositoryProvider.overrideWithValue(
            FakeMapsRepository(isDm: true, maps: [makeMap(visibility: ContentVisibility.players)]),
          ),
        ],
      );
      await tester.tap(find.byKey(const Key('map-m1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-canvas')), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-full-screen')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/campaigns/c1/maps/m1');
    });
  });
}
