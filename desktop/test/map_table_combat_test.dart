import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/library/data/models.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show RaceSummary;
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/catalog_fakes.dart';
import '../../app/test/helpers/character_fakes.dart';
import '../../app/test/helpers/content_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';
import '../../app/test/helpers/party_fakes.dart';

class _Table implements ProjectorOutput {
  final List<TableScene> scenes = [];

  @override
  Stream<void> get closed => const Stream.empty();

  @override
  Future<void> open() async {}

  @override
  Future<void> show(TableScene scene) async => scenes.add(scene);

  @override
  Future<void> refresh(TableScene scene) async {}

  @override
  Future<void> reframe(Rect view) async {}

  @override
  Future<void> pause(bool paused) async {}

  @override
  Future<void> close() async {}
}

Future<void> _pump(
  WidgetTester tester, {
  required FakeEncounterRepository encounter,
  _Table? output,
  Size size = const Size(1600, 900),
  bool desktop = false,
  FakePartyRepository? party,
  FakeLibraryRepository? library,
  AppFakes? fakes,
  SharedPreferences? prefs,
}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/maps/m1',
    size: size,
    desktop: desktop,
    fakes: fakes ?? (party == null ? null : AppFakes(party: party)),
    overrides: [
      fakeImageLoaderOverride(),
      mapsRepositoryProvider.overrideWithValue(
        FakeMapsRepository(
          isDm: true,
          maps: [
            makeMap(pins: [makePin(x: 0.5, y: 0.5)]),
          ],
        ),
      ),
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
      encounterRepositoryProvider.overrideWithValue(encounter),
      libraryRepositoryProvider.overrideWithValue(library ?? FakeLibraryRepository()),
      libraryStorageProvider.overrideWithValue(FakeLibraryStorage()),
      if (output != null) projectorOutputProvider.overrideWithValue(output),
      if (prefs != null) localPreferencesProvider.overrideWithValue(prefs),
    ],
  );
}

FakeEncounterRepository _fight() => FakeEncounterRepository(
  activeId: 'jefe',
  combatants: [
    makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17, hitPointsMax: 21),
    makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
  ],
);

/// Phase 45: the fight is run on the map table, with the map in the middle.
void main() {
  testWidgets('con combate, la iniciativa flota sobre el mapa y la hoja queda a la derecha', (
    tester,
  ) async {
    await _pump(tester, encounter: _fight());

    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('encounter-bar')), findsOneWidget);
    expect(find.textContaining('Turno de'), findsOneWidget);
    // No fixed column: the map takes the whole width, the initiative floats
    // over it, below the islands.
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
    final islands = tester.getRect(find.byKey(const Key('island-maps')));
    expect(canvas.left, lessThanOrEqualTo(panel.left));
    expect(panel.top, greaterThan(islands.top));
    expect(find.byKey(const Key('encounter-toggle-panel')), findsNothing);
    expect(find.byKey(const Key('encounter-dock')), findsNothing);

    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('encounter-dock')));
    final table = tester.getRect(find.byKey(const Key('island-table')));
    expect(table.right, lessThan(dock.left));
    // Same width on both sides.
    expect(dock.width, panel.width);
    expect(find.byKey(const Key('sheet-name-jefe')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('con una hoja abierta, L sigue llevando solo el mapa a la mesa', (tester) async {
    final output = _Table();
    await _pump(tester, encounter: _fight(), output: output);
    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();

    expect(output.scenes, hasLength(1));
    expect(output.scenes.single.mapId, 'm1');
  });

  testWidgets('sin combate no se ve nada del combate; Empezar combate lo abre', (tester) async {
    await _pump(
      tester,
      encounter: FakeEncounterRepository(
        party: [makeCharacterCombatant(id: 'mirela', name: 'Mirela')],
      ),
    );

    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    expect(find.byKey(const Key('encounter-toggle-panel')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Mesa');
    // The table and its projector, straight.
    expect(find.byKey(const Key('island-table')), findsOneWidget);

    // The bar has no fight buttons: "Empezar combate" is in the initiative.
    expect(find.byKey(const Key('encounter-start')), findsNothing);
    // The title in the middle of the bar, as every page; the bar of tools
    // stands on the left edge of the map, low, clear of the islands.
    final bar = tester.getRect(find.byKey(const Key('encounter-bar')));
    final title = tester.getRect(find.byKey(const Key('encounter-title')));
    expect((title.center.dx - bar.center.dx).abs(), lessThan(1));
    final rail = tester.getRect(find.byKey(const Key('tool-rail')));
    expect(rail.top, greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom));
    expect(rail.left, lessThan(40));
    expect(
      rail.bottom,
      greaterThan(tester.view.physicalSize.height / tester.view.devicePixelRatio - 40),
    );
    expect(rail.right, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).left));
    for (final tool in ['initiative', 'characters', 'documents', 'npc']) {
      expect(tester.getSize(find.byKey(Key('tool-rail-$tool'))).width, greaterThanOrEqualTo(40));
    }
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('encounter-panel'));
    expect(find.byKey(const Key('encounter-next')), findsNothing);
    await tester.tap(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-start'))),
    );
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
    // The round, the missing initiatives and the turns, in the window.
    expect(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-next'))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-previous'))),
      findsOneWidget,
    );
    expect(find.byKey(const Key('encounter-add-creature')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Combate');
  });

  testWidgets('en la PC, "Mesa" abre la mesa con el último mapa, sin pasar por el combate', (
    tester,
  ) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      size: const Size(1600, 900),
      desktop: true,
      overrides: [
        fakeImageLoaderOverride(),
        mapsRepositoryProvider.overrideWithValue(
          FakeMapsRepository(
            isDm: true,
            maps: [
              makeMap(),
              makeMap(id: 'm2', name: 'Puerto'),
            ],
          ),
        ),
        loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
        encounterRepositoryProvider.overrideWithValue(FakeEncounterRepository()),
      ],
    );

    await tester.tap(find.byKey(const Key('desktop-nav-table')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('island-table')), findsOneWidget);
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data, makeMap().name);

    // Mapas stays the place to upload maps and edit what the players see:
    // the list and the map beside it, not the table.
    await tester.tap(find.byKey(const Key('desktop-nav-maps')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puerto'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-maps')), findsOneWidget);
    expect(find.byKey(const Key('map-workbench')), findsNothing);
  });

  testWidgets('la hoja de atajos lista también las teclas del combate', (tester) async {
    final fight = _fight();
    await _pump(tester, encounter: fight);
    await tester.sendKeyEvent(LogicalKeyboardKey.f1);
    await tester.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('table-shortcut-hint-$i')), findsOneWidget);
    }
    expect(find.text('Abrir o cerrar Documentos'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    // T from the map table passes the turn.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pumpAndSettle();
    expect(fight.activeId, 'mirela');
  });

  testWidgets('en una laptop (1280×800) con la hoja abierta, las islas no se pisan', (
    tester,
  ) async {
    await _pump(tester, encounter: _fight(), size: const Size(1280, 800));
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Combate');
    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();

    final maps = tester.getRect(find.byKey(const Key('island-maps')));
    final table = tester.getRect(find.byKey(const Key('island-table')));
    final tools = tester.getRect(find.byKey(const Key('island-tools')));
    final center = tester.getRect(find.byKey(const Key('map-canvas'))).expandToInclude(maps);
    expect(maps.overlaps(table), isFalse);
    expect(maps.right, lessThan(table.left));
    expect(
      tools.right,
      lessThanOrEqualTo(tester.getRect(find.byKey(const Key('encounter-dock'))).left),
    );
    expect(center.width, greaterThan(0));
  });

  testWidgets('en una pestaña de la PC, las teclas de la mesa vuelven con ella', (tester) async {
    final output = _Table();
    final fight = _fight();
    await _pump(tester, encounter: fight, output: output, desktop: true);

    // Another tab in front, then back to the table.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(output.scenes, isEmpty);

    await tester.tap(find.byKey(const Key('desktop-tab-0')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(output.scenes.single.mapId, 'm1');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pumpAndSettle();
    expect(fight.activeId, 'mirela');
  });

  testWidgets('en la PC, la flecha del panel de mapas lo oculta en vez de salir', (tester) async {
    await _pump(tester, encounter: _fight(), desktop: true);

    await tester.tap(find.byKey(const Key('workbench-maps-hide')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('island-maps')), findsNothing);
    expect(find.byKey(const Key('workbench-back')), findsNothing);

    await tester.tap(find.byKey(const Key('workbench-maps-show')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('island-maps')), findsOneWidget);
  });

  testWidgets('la barra de herramientas abre y cierra la iniciativa y los personajes', (
    tester,
  ) async {
    final party = FakePartyRepository(
      members: [
        makePartyMember(id: 'ch1', name: 'Mirela', ownerUserId: 'p2'),
        makePartyMember(
          id: 'ch2',
          name: 'Berta la posadera',
          ownerUserId: null,
          classIndex: 'rogue',
        ),
      ],
    );
    await _pump(tester, encounter: _fight(), party: party);
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    expect(find.byKey(const Key('floating-characters')), findsNothing);

    await tester.tap(find.byKey(const Key('tool-rail-characters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);
    // Out of the way of the islands of the map.
    final characters = tester.getRect(find.byKey(const Key('floating-characters')));
    expect(
      characters.top,
      greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom),
    );
    expect(characters.bottom, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).top));

    // The players first, then the NPCs; the one fighting has no "+".
    expect(find.text('Jugadores · 1'), findsOneWidget);
    expect(find.text('PNJ · 1'), findsOneWidget);
    expect(find.byKey(const Key('characters-window-fighting-ch1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('characters-window-add-ch2')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo'), findsWidgets);

    // The initiative, behind the characters: the first click brings it to
    // the front, the second one closes it; its X closes the characters.
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    await tester.tap(find.byKey(const Key('floating-characters-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsNothing);
    // The map is still there and its keys still work.
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('una ventana de herramientas se arrastra y no sale del mapa', (tester) async {
    await _pump(tester, encounter: _fight());
    final before = tester.getRect(find.byKey(const Key('encounter-panel')));
    await tester.drag(find.text('Iniciativa').first, const Offset(200, 40));
    await tester.pumpAndSettle();
    final after = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(after.left, before.left + 200);

    await tester.drag(find.text('Iniciativa').first, const Offset(-5000, -5000));
    await tester.pumpAndSettle();
    // Stopped at the corner of the table, under the bar.
    final bar = tester.getRect(find.byKey(const Key('encounter-bar')));
    final clamped = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(clamped.left, 0);
    expect(clamped.top, bar.bottom);
  });

  testWidgets('Documentos lista los PDF, los recomendados primero, y abre uno con su barra', (
    tester,
  ) async {
    final library = FakeLibraryRepository(
      documents: [
        makeDocument(),
        makeDocument(id: 'd2', title: 'La Mina Perdida', category: LibraryCategory.adventure),
      ],
      recommended: ['d2'],
    );
    await _pump(tester, encounter: _fight(), library: library);

    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsOneWidget);
    // On the right, below the island of the table.
    final documents = tester.getRect(find.byKey(const Key('floating-documents')));
    expect(
      documents.top,
      greaterThan(tester.getRect(find.byKey(const Key('island-table'))).bottom),
    );
    expect(find.text('Recomendados para la campaña'), findsOneWidget);
    final mina = tester.getTopLeft(find.byKey(const Key('documents-window-d2')));
    final rules = tester.getTopLeft(find.byKey(const Key('documents-window-d1')));
    expect(mina.dy, lessThan(rules.dy));

    await tester.enterText(find.byKey(const Key('documents-window-search')), 'mina');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('documents-window-d1')), findsNothing);

    await tester.tap(find.byKey(const Key('documents-window-d2')));
    await tester.pump();
    expect(find.byKey(const Key('documents-window-title')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('documents-window-title'))).data,
      'La Mina Perdida',
    );
    expect(find.byKey(const Key('documents-window-next')), findsOneWidget);

    // The magnifier opens the search of words; Esc closes it and Ctrl+F,
    // with the keys on the document, opens it again.
    await tester.tap(find.byKey(const Key('library-pdf-search-open')));
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('library-pdf-search-field')), 'goblin');
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-status')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('library-pdf-search-field'))).controller!.text,
      isEmpty,
    );
    await tester.tap(find.byKey(const Key('library-pdf-search-close')));
    await tester.pump();
    // The searcher waits half a second before it looks; let it go.
    await tester.pump(const Duration(milliseconds: 600));

    // Closing the window and opening it again comes back to the same PDF.
    await tester.tap(find.byKey(const Key('floating-documents-close')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<Text>(find.byKey(const Key('documents-window-title'))).data,
      'La Mina Perdida',
    );

    await tester.tap(find.byKey(const Key('documents-window-back')));
    await tester.pump();
    expect(find.byKey(const Key('documents-window-list')), findsOneWidget);
  });

  testWidgets('PNJ rápido inventa nombre y raza, se cambian a mano y Guardar crea el PNJ', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(isDm: true);
    final fakes = AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        raceList: const [
          RaceSummary(index: 'dwarf', name: 'Dwarf'),
          RaceSummary(index: 'elf', name: 'Elf'),
          RaceSummary(index: 'tiefling', name: 'Tiefling'),
        ],
      ),
    );
    await _pump(tester, encounter: _fight(), fakes: fakes);

    expect(find.byTooltip('PNJ rápido · G'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsOneWidget);

    // A name made up at once; "Otro" makes another.
    final field = find.byKey(const Key('npc-generator-name'));
    String name() => tester.widget<TextField>(field).controller!.text;
    expect(name(), isNotEmpty);
    await tester.tap(find.byKey(const Key('npc-generator-again')));
    await tester.pump();
    expect(name(), isNotEmpty);

    // Both by hand.
    await tester.enterText(field, 'Brunhilde Rocaviva');
    await tester.tap(find.byKey(const Key('npc-generator-race')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiefling').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('npc-generator-save')));
    await tester.pumpAndSettle();
    expect(characters.created.single.name, 'Brunhilde Rocaviva');
    expect(characters.created.single.owner, (userId: null));
    expect(characters.patches.single.raceIndex, 'tiefling');
    // Activated at once: only an active character is in the party, and so in "+ PNJ".
    expect(characters.activated, ['new1']);
    expect(find.text('Guardado: Brunhilde Rocaviva'), findsOneWidget);
    // And the next one is ready.
    expect(name(), isNot('Brunhilde Rocaviva'));

    // With the race locked, "Otro" changes only the name.
    await tester.tap(find.byKey(const Key('npc-generator-lock')));
    await tester.pump();
    final race = tester
        .widget<DropdownButtonFormField<String>>(find.byKey(const Key('npc-generator-race')))
        .initialValue;
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('npc-generator-again')));
      await tester.pump();
      expect(
        tester
            .widget<DropdownButtonFormField<String>>(find.byKey(const Key('npc-generator-race')))
            .initialValue,
        race,
      );
    }
  });

  testWidgets('con combate en curso, "Guardar y sumar al combate" crea el PNJ y lo suma', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(isDm: true);
    final fight = _fight();
    final fakes = AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        raceList: const [RaceSummary(index: 'half-elf', name: 'Half-Elf')],
      ),
    );
    await _pump(tester, encounter: fight, fakes: fakes);
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('npc-generator-name')), 'Neriane Lindesol');
    await tester.pump();

    await tester.tap(find.byKey(const Key('npc-generator-save-join')));
    await tester.pumpAndSettle();

    expect(characters.activated, ['new1']);
    expect(fight.added, ['new1']);
    expect(find.text('Guardado y sumado al combate: Neriane Lindesol'), findsOneWidget);
  });

  testWidgets('sin combate no hay "Guardar y sumar al combate"; un error al guardar se avisa', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(isDm: true);
    final fakes = AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        raceList: const [RaceSummary(index: 'elf', name: 'Elf')],
      ),
    );
    await _pump(tester, encounter: FakeEncounterRepository(), fakes: fakes);
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('npc-generator-save-join')), findsNothing);

    characters.error = Exception('sin conexión');
    await tester.tap(find.byKey(const Key('npc-generator-save')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(characters.activated, isEmpty);
  });

  testWidgets('I, P, D y G abren y cierran las ventanas; Esc cierra la del frente', (tester) async {
    await _pump(tester, encounter: _fight());
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsOneWidget);
    // Documents in front: D again closes it.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsOneWidget);

    // Esc closes the window in front, the NPC.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsNothing);
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);

    // I brings the initiative to the front, then closes it.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
  });

  testWidgets('la barra de herramientas se pliega en un botón', (tester) async {
    await _pump(tester, encounter: _fight());
    await tester.tap(find.byKey(const Key('tool-rail-fold')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail')), findsNothing);
    expect(find.byKey(const Key('tool-rail-folded')), findsOneWidget);
    // The windows stay as they were.
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-rail-unfold')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail-initiative')), findsOneWidget);
  });

  testWidgets('toda ventana recuerda dónde quedó, su tamaño y si estaba abierta, sin la chinche', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, encounter: _fight(), prefs: prefs);

    await tester.tap(find.byKey(const Key('tool-rail-characters')));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Personajes').last, const Offset(120, 30));
    await tester.pumpAndSettle();
    final moved = tester.getRect(find.byKey(const Key('floating-characters')));
    expect(prefs.getString('table.c1.window.characters'), contains('"open":true'));
    expect(prefs.getString('table.c1.window.characters'), isNot(contains('dock')));

    // Next session: open by itself, where it was.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, encounter: _fight(), prefs: prefs);
    expect(find.byKey(const Key('floating-characters')), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('floating-characters'))), moved);

    // Closed, it stays closed next time.
    await tester.tap(find.byKey(const Key('floating-characters-close')));
    await tester.pumpAndSettle();
    expect(prefs.getString('table.c1.window.characters'), contains('"open":false'));
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, encounter: _fight(), prefs: prefs);
    expect(find.byKey(const Key('floating-characters')), findsNothing);
  });

  testWidgets('la chinche acopla la ventana al costado más cercano y el mapa se achica', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, encounter: _fight(), prefs: prefs);
    final mapBefore = tester.getRect(find.byKey(const Key('island-maps')));
    final floating = tester.getRect(find.byKey(const Key('encounter-panel')));

    // The initiative floats on the left: it docks on the left.
    expect(find.byTooltip('Fijar al costado'), findsWidgets);
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('table-dock-left')));
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(find.byTooltip('Soltar'), findsOneWidget);
    expect(dock.left, 0);
    expect(panel.left, greaterThanOrEqualTo(dock.left));
    expect(panel.right, lessThanOrEqualTo(dock.right));
    // The map makes room: its islands and the bar of tools are beside it, not under it.
    expect(
      tester.getRect(find.byKey(const Key('island-maps'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    expect(tester.getRect(find.byKey(const Key('island-maps'))).left, greaterThan(mapBefore.left));
    expect(
      tester.getRect(find.byKey(const Key('tool-rail'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    expect(
      tester.getRect(find.byKey(const Key('island-tools'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    // Docked it does not move.
    await tester.drag(find.text('Iniciativa').first, const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('encounter-panel'))), panel);

    // The divider changes the width of the panel.
    await tester.drag(find.byKey(const Key('table-dock-left-width')), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('table-dock-left'))).width,
      closeTo(dock.width + 60, 1),
    );

    // The documents float on the right, but there is a panel: they go into it,
    // below the initiative, and the map does not shrink again.
    final mapDocked = tester.getRect(find.byKey(const Key('island-maps')));
    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-documents-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('island-maps'))), mapDocked);
    final top = tester.getRect(find.byKey(const Key('encounter-panel')));
    final below = tester.getRect(find.byKey(const Key('floating-documents')));
    expect(below.top, greaterThan(top.bottom));
    expect(below.width, top.width);
    // Two lists share the height; the divider passes it from one to the other.
    await tester.drag(find.byKey(const Key('table-dock-divider-documents')), const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('encounter-panel'))).height,
      greaterThan(top.height + 40),
    );

    // The characters too, from wherever they float.
    await tester.tap(find.byKey(const Key('tool-rail-characters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-characters-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('floating-characters'))).top,
      greaterThan(tester.getRect(find.byKey(const Key('floating-documents'))).bottom),
    );
    await tester.tap(find.byKey(const Key('floating-documents-pin')));
    await tester.pumpAndSettle();

    // Remembered: docked, in order, with the widths.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, encounter: _fight(), prefs: prefs);
    expect(find.byKey(const Key('table-dock-left')), findsOneWidget);
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('table-dock-left'))).width,
      closeTo(dock.width + 60, 1),
    );
    expect(
      tester.getRect(find.byKey(const Key('floating-characters'))).top,
      greaterThan(tester.getRect(find.byKey(const Key('encounter-panel'))).bottom),
    );

    // Released: it floats again where it floated, and the map takes the room back.
    await tester.tap(find.byKey(const Key('floating-characters-pin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-left')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('encounter-panel'))), floating);
    expect(tester.getRect(find.byKey(const Key('island-maps'))).left, mapBefore.left);
  });

  testWidgets('PNJ rápido fijado toma su alto natural y la iniciativa el resto', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, encounter: _fight(), prefs: prefs);
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('table-dock-left')));
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-npc-pin')));
    await tester.pumpAndSettle();

    final npc = tester.getRect(find.byKey(const Key('floating-npc')));
    final initiative = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(npc.height, closeTo(340, 1));
    expect(npc.top, greaterThan(initiative.bottom));
    // No hole: the initiative takes the rest, down to the NPC.
    expect(initiative.height, greaterThan(dock.height - 340 - 40));
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(tester.takeException(), isNull);

    // The divider changes the height of the NPC, and it is remembered.
    await tester.drag(find.byKey(const Key('table-dock-divider-npc')), const Offset(0, 60));
    await tester.pumpAndSettle();
    final resized = tester.getRect(find.byKey(const Key('floating-npc'))).height;
    expect(resized, lessThan(330));
    expect(prefs.getString('table.c1.window.npc'), contains('"dockHeight":${resized.round()}'));
  });

  testWidgets('los paneles guardados en los dos lados se juntan en el de la iniciativa', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'table.c1.window.initiative': '{"open":true,"dock":"right"}',
      'table.c1.window.characters': '{"open":true,"dock":"left"}',
      'table.c1.dock': '{"left":360,"right":360,"order":["characters","initiative"]}',
    });
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, encounter: _fight(), prefs: prefs);

    expect(find.byKey(const Key('table-dock-left')), findsNothing);
    final dock = tester.getRect(find.byKey(const Key('table-dock-right')));
    for (final key in ['encounter-panel', 'floating-characters']) {
      final rect = tester.getRect(find.byKey(Key(key)));
      expect(rect.left, greaterThanOrEqualTo(dock.left));
      expect(rect.right, lessThanOrEqualTo(dock.right));
    }
    expect(prefs.getString('table.c1.window.characters'), contains('"dock":"right"'));
  });

  testWidgets('el ? de cada ventana explica la herramienta; el de la barra, toda la mesa', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, encounter: _fight(), prefs: prefs, desktop: true);
    // The first time on the computer the "?" of the bar is marked, once.
    expect(find.byKey(const Key('tool-rail-help-highlight')), findsOneWidget);
    expect(prefs.getBool('table.helpSeen'), isTrue);

    await tester.tap(find.byKey(const Key('floating-initiative-help')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-help-initiative')), findsOneWidget);
    expect(find.textContaining('Tirar iniciativa'), findsWidgets);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tool-rail-help')));
    await tester.pumpAndSettle();
    expect(find.text('Herramientas de la mesa'), findsOneWidget);
    // The tools with their keys and the keys of the map.
    expect(find.text('Abrir o cerrar PNJ rápido'), findsOneWidget);
    expect(find.byKey(const Key('table-shortcut-reveal')), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-rail-help-highlight')), findsNothing);
  });

  testWidgets('la ventana con foco lleva el borde arcano y abre sin tapar las islas', (
    tester,
  ) async {
    await _pump(tester, encounter: _fight());
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(panel.top, greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom));
    expect(panel.bottom, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).top));
    expect(panel.left, greaterThan(tester.getRect(find.byKey(const Key('tool-rail'))).right));

    FloatingPanel window() =>
        tester.widget<FloatingPanel>(find.byKey(const Key('encounter-panel')));
    expect(window().focused, isFalse);
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    // Alone, it is in front: the click closes it; I opens it with focus.
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(window().focused, isTrue);
  });
}
