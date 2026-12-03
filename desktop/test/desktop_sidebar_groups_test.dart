import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/files_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';
import '../../app/test/helpers/fakes.dart';

const _tall = Size(1400, 1400);

Future<void> _pump(WidgetTester tester, String location, {CampaignRole? role}) {
  final storage = FakeLibraryStorage();
  final dm = role?.isAtLeastDm ?? true;
  return pumpRealApp(
    tester,
    location: location,
    size: _tall,
    desktop: true,
    fakes: role == null
        ? null
        : AppFakes(campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)])),
    overrides: [
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: dm)),
      mapsRepositoryProvider.overrideWithValue(FakeMapsRepository(isDm: dm)),
      libraryRepositoryProvider.overrideWithValue(FakeLibraryRepository()),
      libraryStorageProvider.overrideWithValue(storage),
      filesRepositoryProvider.overrideWithValue(FakeFilesRepository(storage: storage)),
    ],
  );
}

String _entry(WidgetTester tester, String key) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(Key('desktop-nav-$key')), matching: find.byType(Text)),
    )
    .data!;

String _tab(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('desktop-tab-label-0'))).data!;

void _expectOrder(WidgetTester tester, List<String> keys) {
  final tops = [for (final k in keys) tester.getTopLeft(find.byKey(Key(k))).dy];
  for (var i = 1; i < tops.length; i++) {
    expect(tops[i], greaterThan(tops[i - 1]), reason: '${keys[i - 1]} before ${keys[i]}');
  }
}

void main() {
  testWidgets('the DM sees five groups with their entries in order', (tester) async {
    await _pump(tester, '/campaigns/c1/dm');

    for (final header in ['GAME', 'WORLD', 'TRADE', 'REFERENCE', 'CAMPAIGN']) {
      expect(find.text(header), findsOneWidget);
    }
    _expectOrder(tester, [
      'desktop-group-game',
      'desktop-nav-role',
      'desktop-nav-table',
      'desktop-nav-characters',
      'desktop-group-world',
      'desktop-nav-maps',
      'desktop-nav-lore',
      'desktop-nav-sessions',
      'desktop-nav-journal',
      'desktop-group-trade',
      'desktop-nav-shops',
      'desktop-nav-content',
      'desktop-group-reference',
      'desktop-nav-compendium',
      'desktop-nav-library',
      'desktop-nav-dice',
      'desktop-group-campaign',
      'desktop-nav-members',
      'desktop-nav-settings',
    ]);
    expect(_entry(tester, 'table'), 'Combat and map');
    expect(_entry(tester, 'content'), 'Items');
    expect(find.byKey(const Key('desktop-nav-library')), findsOneWidget);
    expect(find.text('Documents'), findsNothing);
  });

  testWidgets('a player sees My session and no Combat and map', (tester) async {
    await _pump(tester, '/campaigns/c1/player', role: CampaignRole.player);

    expect(_entry(tester, 'role'), 'My session');
    expect(find.byKey(const Key('desktop-nav-table')), findsNothing);
    expect(find.byKey(const Key('desktop-group-game')), findsOneWidget);
    expect(find.byKey(const Key('desktop-nav-characters')), findsOneWidget);
  });

  testWidgets('without a campaign only the Reference group shows', (tester) async {
    await _pump(tester, '/');

    expect(find.byKey(const Key('desktop-group-reference')), findsOneWidget);
    for (final group in ['game', 'world', 'trade', 'campaign']) {
      expect(find.byKey(Key('desktop-group-$group')), findsNothing);
    }
    await tester.tap(find.byKey(const Key('desktop-nav-library')));
    await tester.pumpAndSettle();
    expect(_tab(tester), 'Library');
  });

  testWidgets('every entry opens a tab and a screen with its own name', (tester) async {
    await _pump(tester, '/campaigns/c1/dm');

    for (final key in [
      'table',
      'characters',
      'maps',
      'lore',
      'sessions',
      'journal',
      'shops',
      'content',
      'library',
      'dice',
      'members',
      'settings',
      'role',
    ]) {
      final label = _entry(tester, key);
      await tester.tap(find.byKey(Key('desktop-nav-$key')));
      await tester.pumpAndSettle();
      expect(_tab(tester), label, reason: key);
    }
  });

  testWidgets('Items and Library carry the sidebar name in their title', (tester) async {
    await _pump(tester, '/campaigns/c1/dm');

    for (final key in ['content', 'library']) {
      await tester.tap(find.byKey(Key('desktop-nav-$key')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(_entry(tester, key))),
        findsOneWidget,
        reason: key,
      );
    }
  });
}
