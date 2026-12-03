import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/ui/campaign_table_page.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_fakes.dart';
import 'helpers/encounter_fakes.dart';

void main() {
  Future<SharedPreferences> pump(
    WidgetTester tester, {
    required List<dynamic> maps,
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/table',
      size: const Size(1400, 900),
      overrides: [
        localPreferencesProvider.overrideWithValue(prefs),
        fakeImageLoaderOverride(),
        mapsRepositoryProvider.overrideWithValue(FakeMapsRepository(isDm: true, maps: [...maps])),
        loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
        encounterRepositoryProvider.overrideWithValue(FakeEncounterRepository()),
      ],
    );
    return prefs;
  }

  String mapName(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data!;

  testWidgets('opens the first map and remembers the chosen one', (tester) async {
    final prefs = await pump(
      tester,
      maps: [
        makeMap(),
        makeMap(id: 'm2', name: 'Puerto'),
      ],
    );
    expect(mapName(tester), makeMap().name);
    expect(prefs.getString(lastTableMapKey('c1')), 'm1');

    await tester.tap(find.byKey(const Key('workbench-map-m2')));
    await tester.pumpAndSettle();
    expect(mapName(tester), 'Puerto');
    expect(prefs.getString(lastTableMapKey('c1')), 'm2');
  });

  testWidgets('returns to the last map it showed', (tester) async {
    await pump(
      tester,
      maps: [
        makeMap(),
        makeMap(id: 'm2', name: 'Puerto'),
      ],
      saved: {lastTableMapKey('c1'): 'm2'},
    );
    expect(mapName(tester), 'Puerto');
  });

  testWidgets('without maps, it goes to Maps', (tester) async {
    await pump(tester, maps: const []);
    expect(find.byKey(const Key('table-no-maps')), findsOneWidget);
    await tester.tap(find.byKey(const Key('table-go-maps')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-maps')), findsOneWidget);
  });
}
