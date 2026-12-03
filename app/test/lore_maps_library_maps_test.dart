import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/core/files/image_upload.dart';
import 'package:opentrpg_core/core/files/stored_file.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps', () {
    testWidgets('the tab lists the returned maps', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        maps: FakeMapsRepository(
          maps: [
            makeMap(),
            makeMap(id: 'm2', name: 'Mapa oculto', visibility: ContentVisibility.dmOnly),
          ],
        ),
      );
      await openGeneralSection(tester, 'maps');
      expect(find.text('Costa de las Brumas'), findsOneWidget);
      expect(find.text('Mapa oculto'), findsNothing);
      expect(find.byKey(const Key('maps-new')), findsNothing);
    });

    testWidgets('the DM can upload maps and sees the badge on hidden ones', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        maps: FakeMapsRepository(
          maps: [makeMap(id: 'm2', name: 'Mapa oculto', visibility: ContentVisibility.dmOnly)],
          isDm: true,
        ),
      );
      await openGeneralSection(tester, 'maps');
      expect(find.byKey(const Key('maps-new')), findsOneWidget);
      expect(find.text('GM only'), findsOneWidget);
    });

    testWidgets('the DM uploads a map: MapImage image and then creates the map', (tester) async {
      final repository = FakeMapsRepository(isDm: true);
      final files = FakeFilesRepository();
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        maps: repository,
        files: files,
        overrides: [imagePickerProvider.overrideWithValue(FakeImagePicker())],
      );
      await openGeneralSection(tester, 'maps');
      await tester.tap(find.byKey(const Key('maps-new')));
      await tester.pumpAndSettle();

      expect(files.uploads.single.kind, FileKind.mapImage);
      expect(files.uploads.single.campaignId, 'c1');
      await tester.enterText(find.byKey(const Key('map-field-name')), 'Isla Calavera');
      expect(find.text('Start covered'), findsOneWidget);
      final startCovered = find.byKey(const Key('map-field-start-covered'));
      expect(tester.widget<SwitchListTile>(startCovered).value, isTrue);
      await tester.tap(find.byKey(const Key('map-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.created, [
        (name: 'Isla Calavera', fileId: 'up1', visibility: 'Players', startCovered: true),
      ]);
      expect(find.text('Isla Calavera'), findsOneWidget);
    });

    testWidgets('the DM can upload a map uncovered by turning off "Start covered"', (tester) async {
      final repository = FakeMapsRepository(isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        maps: repository,
        files: FakeFilesRepository(),
        overrides: [imagePickerProvider.overrideWithValue(FakeImagePicker())],
      );
      await openGeneralSection(tester, 'maps');
      await tester.tap(find.byKey(const Key('maps-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-field-start-covered')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.created.single.startCovered, isFalse);
    });

    testWidgets('the player sees neither the DmOnly pin nor the create pin button', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [mapWithPins], isDm: false),
      );
      expect(find.byKey(const Key('map-pin-p1')), findsOneWidget);
      expect(find.byKey(const Key('map-pin-p2')), findsNothing);
      expect(find.byKey(const Key('map-add-pin')), findsNothing);
    });

    testWidgets('the DM sees every pin and the create button', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: FakeMapsRepository(maps: [mapWithPins], isDm: true),
      );
      expect(find.byKey(const Key('map-pin-p1')), findsOneWidget);
      expect(find.byKey(const Key('map-pin-p2')), findsOneWidget);
      expect(find.byKey(const Key('map-add-pin')), findsOneWidget);
    });

    testWidgets('pins are placed by their relative position', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [mapWithPins]),
      );
      final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
      expect(canvas.width / canvas.height, closeTo(2, 0.01));
      final pin = tester.getRect(find.byKey(const Key('map-pin-p1')));
      expect(pin.center.dx, closeTo(canvas.left + canvas.width * 0.25, 0.5));
      expect(pin.bottom, closeTo(canvas.top + canvas.height * 0.5, 0.5));
    });
  });

  group('character portrait', () {
    testWidgets('the owner changes the portrait: uploads Portrait and assigns it', (tester) async {
      final characters = FakeCharactersRepository(characters: [makeCharacterJson()]);
      final files = FakeFilesRepository();
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/characters/ch1',
        characters: characters,
        files: files,
        overrides: [imagePickerProvider.overrideWithValue(FakeImagePicker())],
      );
      await tester.tap(find.byKey(const Key('character-avatar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-remove')), findsNothing);
      await tester.tap(find.byKey(const Key('portrait-pick')));
      await tester.pumpAndSettle();

      final upload = files.uploads.single;
      expect(upload.kind, FileKind.portrait);
      expect(upload.campaignId, 'c1');
      expect(upload.characterId, 'ch1');
      expect(characters.portraits, ['up1']);
      expect(find.text('Portrait updated.'), findsOneWidget);
    });

    testWidgets('someone who is neither owner nor DM cannot change the portrait', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/characters/ch1',
        characters: FakeCharactersRepository(characters: [makeCharacterJson(ownerUserId: 'p2')]),
      );
      expect(find.byKey(const Key('character-avatar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('character-avatar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-pick')), findsNothing);
    });

    testWidgets('with a portrait it offers to remove it', (tester) async {
      final characters = FakeCharactersRepository(
        characters: [makeCharacterJson()..['portraitUrl'] = '/api/v1/files/p1'],
      );
      await pumpLoreMapsLibraryApp(tester, location: '/characters/ch1', characters: characters);
      await tester.tap(find.byKey(const Key('character-avatar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('portrait-remove')));
      await tester.pumpAndSettle();
      expect(characters.portraits, [null]);
    });
  });
}
