import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/session/data/models.dart' show DirectMessage;

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('campaign shell bar and menu', () {
    testWidgets('the DM sees only "To approve" and the rest in the menu with icon and text', (
      tester,
    ) async {
      await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: buildCampaignFakes());

      expect(find.byTooltip('To approve'), findsOneWidget);
      expect(find.byKey(const Key('campaign-messages-button')), findsNothing);
      expect(find.byTooltip('Transactions'), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('campaign-menu')));
      for (final key in ['transactions', 'settings', 'documents']) {
        final item = find.byKey(Key('campaign-menu-$key'));
        expect(item, findsOneWidget);
        expect(find.descendant(of: item, matching: find.byType(AppIcon)), findsOneWidget);
      }
      expect(find.byKey(const Key('campaign-menu-change-requests')), findsNothing);
    });

    testWidgets('the player sees "Messages" with a badge and the requests in the menu', (
      tester,
    ) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/general',
        fakes: buildCampaignFakes(
          role: CampaignRole.player,
          messages: FakeMessagesRepository(
            messages: const [
              DirectMessage(id: 'm1', campaignId: 'c1', characterId: 'ch1', body: 'Hola'),
              DirectMessage(id: 'm2', campaignId: 'c1', characterId: 'ch1', body: 'Cuidado'),
            ],
          ),
        ),
      );

      expect(find.text('Player'), findsOneWidget);
      expect(find.byKey(const Key('change-requests-button')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('campaign-messages-badge')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('campaign-messages-button')));
      expect(locationOf(router), '/campaigns/c1/general');
      expect(
        find.descendant(
          of: find.byKey(const Key('campaign-messages-sheet')),
          matching: find.text('Cuidado'),
        ),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byKey(const Key('campaign-messages-sheet')))).pop();
      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.byKey(const Key('campaign-menu')));
      expect(find.byKey(const Key('campaign-menu-change-requests')), findsOneWidget);
    });

    testWidgets('at 1.3x on 400 dp the long name wraps to two lines before being clipped', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/general',
        size: const Size(400, 860),
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(name: 'Torre Negra del Sur')],
          ),
        ),
      );

      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(const Key('campaign-title')),
          matching: find.byType(RichText),
        ),
      );
      expect(title.didExceedMaxLines, isFalse);
      final lineHeight = title.getFullHeightForCaret(const TextPosition(offset: 0));
      expect(title.size.height, greaterThan(lineHeight * 1.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the app bar switches tabs and keeps the campaigns one', (tester) async {
      final router = await pumpRealApp(tester, location: '/', fakes: buildCampaignFakes());

      await tapAndSettle(tester, find.byKey(const Key('nav-compendium')));
      expect(locationOf(router), AppRoutes.compendium);
      await tapAndSettle(tester, find.byKey(const Key('nav-dice')));
      expect(locationOf(router), AppRoutes.dice);
      await tapAndSettle(tester, find.byKey(const Key('nav-profile')));
      expect(locationOf(router), AppRoutes.profile);
      expect(find.byKey(const Key('profile-list')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('nav-campaigns')));
      expect(locationOf(router), AppRoutes.home);
      expect(find.text('La Mina Perdida'), findsOneWidget);
    });
  });
}
