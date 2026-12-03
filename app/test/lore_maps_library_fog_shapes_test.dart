import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';

import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps: fog shapes', () {
    testWidgets('a map whose fog has not arrived is fully covered for the player', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [foggyMap]),
      );

      expect(find.byKey(const Key('map-fog-pending')), findsOneWidget);
      expect(find.byKey(const Key('map-fog')), findsNothing);
    });

    testWidgets('the DM reveals a dragged rectangle and covers everything again', (tester) async {
      final repository = FakeMapsRepository(
        maps: [foggyMap],
        fogs: {'m1': halfFogImage},
        isDm: true,
      );
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      await tester.tap(find.byKey(const Key('map-fog-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-fog-reveal')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-fog-size')), findsNothing);

      final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
      Offset at(double x, double y) =>
          Offset(canvas.left + canvas.width * x, canvas.top + canvas.height * y);
      await tester.dragFrom(at(0.1, 0.2), at(0.4, 0.8) - at(0.1, 0.2));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final revealed = FogMask.tryDecode(repository.fogPuts.single.png)!;
      expect(revealed.at(5, 5), FogMask.revealed);
      expect(revealed.at(1, 5), FogMask.covered);
      expect(revealed.at(5, 0), FogMask.covered);

      await tester.ensureVisible(find.byKey(const Key('fog-cover-all')));
      expect(find.text('Cover all'), findsOneWidget);
      await tester.tap(find.byKey(const Key('fog-cover-all')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(repository.fogPuts, hasLength(2));
      final all = FogMask.tryDecode(repository.fogPuts.last.png)!;
      expect(all.pixels.every((v) => v == FogMask.covered), isTrue);
    });
  });
}
