import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'combat_page_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

const _landscape = Size(850, 400);
const _portrait = Size(400, 850);

bool _onScreen(WidgetTester tester, String key) {
  final finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) return false;
  final rect = tester.getRect(finder);
  final screen = Offset.zero & tester.view.physicalSize;
  return rect.overlaps(screen) && rect.bottom > 0;
}

Future<void> _scroll(WidgetTester tester, double dy) async {
  await tester.drag(find.byKey(const Key('combat-tabs')), Offset(0, dy), warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  group('combat in landscape', () {
    testWidgets('only the section tabs stay pinned; the rest returns when scrolling up', (
      tester,
    ) async {
      await pumpCombatCharacterPage(tester, _landscape);
      expect(_onScreen(tester, 'character-title'), isTrue);
      expect(_onScreen(tester, 'character-tabs'), isTrue);
      expect(_onScreen(tester, 'combat-status'), isTrue);
      expect(_onScreen(tester, 'combat-tabs'), isTrue);
      final tabsTop = tester.getTopLeft(find.byKey(const Key('combat-tabs'))).dy;

      await _scroll(tester, -300);
      expect(_onScreen(tester, 'character-title'), isFalse);
      expect(_onScreen(tester, 'character-tabs'), isFalse);
      expect(_onScreen(tester, 'combat-status'), isFalse);
      expect(_onScreen(tester, 'combat-tabs'), isTrue);
      expect(tester.getTopLeft(find.byKey(const Key('combat-tabs'))).dy, lessThan(tabsTop));
      expect(tester.getTopLeft(find.byKey(const Key('combat-tabs'))).dy, 0);
      expect(tester.takeException(), isNull);

      await _scroll(tester, 50);
      expect(_onScreen(tester, 'combat-status'), isTrue);
      expect(_onScreen(tester, 'character-tabs'), isTrue);
      expect(_onScreen(tester, 'combat-tabs'), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('in "My session" the status header also leaves when scrolling down', (
      tester,
    ) async {
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: combatCharactersRepo(),
      );
      await pumpRealApp(tester, location: '/campaigns/c1/player', fakes: fakes, size: _landscape);
      expect(find.byKey(const Key('player-combat')), findsOneWidget);
      expect(_onScreen(tester, 'combat-status'), isTrue);

      await _scroll(tester, -300);
      expect(_onScreen(tester, 'combat-status'), isFalse);
      expect(_onScreen(tester, 'combat-tabs'), isTrue);
      expect(_onScreen(tester, 'player-subview'), isTrue);

      await _scroll(tester, 50);
      expect(_onScreen(tester, 'combat-status'), isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('combat in portrait', () {
    testWidgets('the status header and the tabs do not move when scrolling', (tester) async {
      await pumpCombatCharacterPage(tester, _portrait);
      final status = tester.getRect(find.byKey(const Key('combat-status')));
      final tabs = tester.getRect(find.byKey(const Key('combat-tabs')));
      final title = tester.getRect(find.byKey(const Key('character-title')));

      await tester.drag(
        find.byKey(const Key('combat-section-actions')),
        const Offset(0, -300),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('combat-status'))), status);
      expect(tester.getRect(find.byKey(const Key('combat-tabs'))), tabs);
      expect(tester.getRect(find.byKey(const Key('character-title'))), title);
      expect(tester.takeException(), isNull);
    });
  });
}
