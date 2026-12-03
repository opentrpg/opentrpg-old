import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/maps/data/models.dart' show parsePinColor;

import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps', () {
    testWidgets('tapping a pin opens the sheet with a markdown note and a lore link', (
      tester,
    ) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [mapWithPins]),
        lore: FakeLoreRepository(
          entries: [makeLore(id: 'l1', title: 'Valle del Norte')],
          content: const {'l1': 'Un valle frío.'},
        ),
      );
      await tester.tap(find.byKey(const Key('map-pin-p1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pin-sheet')), findsOneWidget);
      expect(find.text('Fortaleza'), findsWidgets);
      expect(find.textContaining('torre'), findsOneWidget);
      expect(find.byKey(const Key('pin-edit')), findsNothing);
      expect(find.byKey(const Key('pin-delete')), findsNothing);

      await tester.tap(find.byKey(const Key('pin-lore-link')));
      await tester.pumpAndSettle();
      expect(find.text('Un valle frío.'), findsOneWidget);
    });

    testWidgets('the DM creates a pin at the centre from the button', (tester) async {
      final repository = FakeMapsRepository(maps: [mapWithPins], isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      await tester.tap(find.byKey(const Key('map-add-pin')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-field-title')), 'Taberna');
      await tester.tap(find.byKey(const Key('pin-icon-city')));
      await tester.tap(find.byKey(const Key('pin-form-submit')));
      await tester.pumpAndSettle();

      final created = repository.createdPins.single;
      expect(created.draft.title, 'Taberna');
      expect(created.draft.icon.apiValue, 'city');
      expect(created.x, closeTo(0.5, 0.01));
      expect(created.y, closeTo(0.5, 0.01));
      expect(find.byKey(const Key('map-pin-new1')), findsOneWidget);
    });

    testWidgets('the DM creates a pin with a long press at the tapped position', (tester) async {
      final repository = FakeMapsRepository(maps: [mapWithPins], isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
      await tester.longPressAt(
        Offset(canvas.left + canvas.width * 0.8, canvas.top + canvas.height * 0.2),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-field-title')), 'Puerto');
      await tester.tap(find.byKey(const Key('pin-form-submit')));
      await tester.pumpAndSettle();

      final created = repository.createdPins.single;
      expect(created.x, closeTo(0.8, 0.01));
      expect(created.y, closeTo(0.2, 0.01));
    });

    testWidgets('the DM drags a pin and the new position is saved on release', (tester) async {
      final repository = FakeMapsRepository(maps: [mapWithPins], isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('map-pin-p1'))),
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(20, 0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();

      final moved = repository.movedPins.single;
      expect(moved.pinId, 'p1');
      expect(moved.x, greaterThan(0.25));
    });

    testWidgets('the DM deletes a pin from the sheet', (tester) async {
      final repository = FakeMapsRepository(maps: [mapWithPins], isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      await tester.tap(find.byKey(const Key('map-pin-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pin-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(repository.deletedPins, ['p1']);
      expect(find.byKey(const Key('map-pin-p1')), findsNothing);
    });

    test('parsePinColor accepts #RRGGBB and discards the rest', () {
      expect(parsePinColor('#D32F2F'), isNotNull);
      expect(parsePinColor('rojo'), isNull);
      expect(parsePinColor(null), isNull);
    });
  });
}
