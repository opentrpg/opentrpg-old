import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'combat_page_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

double _combatTop(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(const Key('combat-section-actions'))).dy;

void main() {
  group('fixed combat height on a phone', () {
    testWidgets('scrollable content starts before 340 px in "Personaje › Combate"', (tester) async {
      await pumpCombatCharacterPage(tester, combatPortraitPhone);
      expect(find.byKey(const Key('combat-view')), findsOneWidget);
      expect(find.byKey(const Key('character-status')), findsNothing);
      expect(find.byKey(const Key('character-edit')), findsNothing);
      expect(find.byKey(const Key('character-title')), findsOneWidget);
      expect(find.byKey(const Key('combat-tab-actions')), findsOneWidget);
      expect(_combatTop(tester), lessThanOrEqualTo(340));
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('tab-detail')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('character-status')), findsOneWidget);
      expect(find.byKey(const Key('character-edit')), findsOneWidget);
      expect(find.byKey(const Key('character-detail-tabs')), findsOneWidget);
    });

    testWidgets('scrollable content starts before 340 px in "My session"', (tester) async {
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: combatCharactersRepo(),
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/player',
        fakes: fakes,
        size: combatPortraitPhone,
      );
      expect(find.byKey(const Key('player-combat')), findsOneWidget);
      final name = tester.getRect(find.text('Thorin'));
      final switcher = tester.getRect(find.byKey(const Key('player-subview')));
      expect(name.right <= switcher.left, isTrue);
      expect((name.center.dy - switcher.center.dy).abs(), lessThan(12));
      expect(find.byKey(const Key('player-character-name')), findsNothing);
      expect(_combatTop(tester), lessThanOrEqualTo(340));
      expect(tester.takeException(), isNull);
    });
  });
}
