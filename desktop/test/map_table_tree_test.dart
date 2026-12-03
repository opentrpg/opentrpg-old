import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';
import 'map_table_helpers.dart';

void main() {
  group('árbol de mapas', () {
    FakeMapsRepository tree() => FakeMapsRepository(
      isDm: true,
      maps: [
        makeMap(
          id: 'mundo',
          name: 'Thar',
          pins: [makePin(id: 'a', x: 0.3, y: 0.3, linkedMapId: 'ciudad')],
        ),
        makeMap(
          id: 'ciudad',
          name: 'Puerto Sombrío',
          pins: [
            makePin(id: 'b', x: 0.5, y: 0.5, linkedMapId: 'taberna'),
            makePin(id: 'c', x: 0.6, y: 0.6, linkedMapId: 'mundo'),
          ],
        ),
        makeMap(id: 'taberna', name: 'El Ancla'),
        makeMap(id: 'suelto', name: 'Bosque'),
      ],
    );

    Future<void> pumpTree(WidgetTester tester, String mapId) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/maps/$mapId',
        size: desktopSize,
        overrides: [
          fakeImageLoaderOverride(),
          mapsRepositoryProvider.overrideWithValue(tree()),
          loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
        ],
      );
    }

    double indent(WidgetTester tester, String id) => tester
        .getTopLeft(
          find.descendant(
            of: find.byKey(Key('workbench-map-$id')),
            matching: find.text(
              {
                'mundo': 'Thar',
                'ciudad': 'Puerto Sombrío',
                'taberna': 'El Ancla',
                'suelto': 'Bosque',
              }[id]!,
            ),
          ),
        )
        .dx;

    testWidgets('la lista sale en árbol y arriba la ruta del mapa abierto', (tester) async {
      await pumpTree(tester, 'taberna');

      expect(indent(tester, 'ciudad'), greaterThan(indent(tester, 'mundo')));
      expect(indent(tester, 'taberna'), greaterThan(indent(tester, 'ciudad')));
      expect(indent(tester, 'suelto'), indent(tester, 'mundo'));
      expect(
        tester.getTopLeft(find.byKey(const Key('workbench-map-taberna'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('workbench-map-suelto'))).dy),
      );

      expect(find.byKey(const Key('workbench-path-mundo')), findsOneWidget);
      expect(find.byKey(const Key('workbench-path-ciudad')), findsOneWidget);
      await tester.tap(find.byKey(const Key('workbench-path-mundo')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data, 'Thar');
      expect(find.byKey(const Key('workbench-path')), findsNothing);
    });

    testWidgets('clic derecho elige de qué mapa cuelga, y se puede volver a lo automático', (
      tester,
    ) async {
      await pumpTree(tester, 'mundo');

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-parent-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-parent-taberna')));
      await tester.pumpAndSettle();
      expect(indent(tester, 'suelto'), greaterThan(indent(tester, 'taberna')));

      await tester.tap(find.byKey(const Key('workbench-map-mundo')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-parent-ciudad')), findsNothing);
      await tester.tap(find.byKey(const Key('map-parent-auto')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-parent-auto')));
      await tester.pumpAndSettle();
      expect(indent(tester, 'suelto'), indent(tester, 'mundo'));
    });

    testWidgets('el clic derecho también oculta un mapa a los jugadores y lo vuelve a mostrar, '
        'con advertencia', (tester) async {
      await pumpTree(tester, 'mundo');
      Finder badge(String id) =>
          find.descendant(of: find.byKey(Key('workbench-map-$id')), matching: find.text('DM only'));
      expect(badge('suelto'), findsNothing);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Hide from players'), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Hide «Bosque» from players'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsNothing);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsOneWidget);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Show to players'), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Show «Bosque» to players'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsNothing);
    });
  });
}
