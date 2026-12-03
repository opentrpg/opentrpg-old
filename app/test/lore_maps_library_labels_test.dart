import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps: labels and links', () {
    testWidgets('labels are placed by labelOffsetX/Y or under the point', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(
          maps: [
            makeMap(
              pins: [
                makePin(id: 'p1', title: 'Torre', labelOffsetX: 0.1, labelOffsetY: -0.2),
                makePin(id: 'p2', title: 'Faro', x: 0.6, y: 0.4),
              ],
            ),
          ],
        ),
      );
      final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
      final moved = tester.getRect(
        find.descendant(of: find.byKey(const Key('map-label-p1')), matching: find.text('Torre')),
      );
      expect(moved.center.dx, closeTo(canvas.left + canvas.width * 0.35, 1));
      expect(moved.center.dy, closeTo(canvas.top + canvas.height * 0.3, 1));

      final below = tester.getRect(
        find.descendant(of: find.byKey(const Key('map-label-p2')), matching: find.text('Faro')),
      );
      expect(below.center.dx, closeTo(canvas.left + canvas.width * 0.6, 1));
      expect(below.top - (canvas.top + canvas.height * 0.4), inInclusiveRange(0, 6));
    });

    testWidgets('a point with a link offers "Abrir mapa" and opens the linked map', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(
          maps: [
            makeMap(
              pins: [makePin(id: 'p1', title: 'Puerta', linkedMapId: 'm2')],
            ),
            makeMap(id: 'm2', name: 'Ciudad de Puerta'),
          ],
        ),
      );
      await tester.tap(find.byKey(const Key('map-pin-p1')));
      await tester.pumpAndSettle();
      expect(find.text('Open map'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pin-open-map')));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Ciudad de Puerta'), findsOneWidget);
    });

    testWidgets('a point without a link does not offer "Abrir mapa"', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [mapWithPins]),
      );
      await tester.tap(find.byKey(const Key('map-pin-p1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pin-open-map')), findsNothing);
    });

    testWidgets('the DM chooses in the form the map the point leads to', (tester) async {
      final repository = FakeMapsRepository(
        maps: [
          mapWithPins,
          makeMap(id: 'm2', name: 'Ciudad'),
        ],
        isDm: true,
      );
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      await tester.tap(find.byKey(const Key('map-add-pin')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pin-field-title')), 'Puerta');
      await tester.tap(find.byKey(const Key('pin-field-linked-map')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ciudad').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pin-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.createdPins.single.draft.linkedMapId, 'm2');
    });
  });
}
