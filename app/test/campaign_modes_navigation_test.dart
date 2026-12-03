import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('campaign shell navigation', () {
    testWidgets('from home the campaign opens in the role view and tabs can be switched', (
      tester,
    ) async {
      final router = await pumpRealApp(tester, location: '/', fakes: buildCampaignFakes());

      expect(find.byKey(const Key('app-nav-bar')), findsOneWidget);
      await tapAndSettle(tester, find.text('La Mina Perdida'));
      expect(locationOf(router), '/campaigns/c1/dm');
      expect(find.byKey(const Key('dm-session')), findsOneWidget);
      expect(find.byKey(const Key('app-nav-bar')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('nav-characters')));
      expect(locationOf(router), '/campaigns/c1/characters');
      expect(find.byKey(const Key('campaign-characters')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('nav-general')));
      expect(locationOf(router), '/campaigns/c1/general');
      expect(find.byKey(const Key('campaign-general')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('nav-dm')));
      expect(find.byKey(const Key('dm-session')), findsOneWidget);
    });

    testWidgets('a Campaign card opens its section as a full page', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/general',
        fakes: buildCampaignFakes(),
      );

      await openGeneralSection(tester, 'members');
      expect(locationOf(router), '/campaigns/c1/general/members');
      expect(find.text('Usuario Demo (you)'), findsOneWidget);
      expect(find.byKey(const Key('nav-general')), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-general')), findsOneWidget);
    });

    testWidgets('Back returns to Campaigns from another tab instead of closing the app', (
      tester,
    ) async {
      final router = await pumpRealApp(tester, location: '/', fakes: buildCampaignFakes());

      await tapAndSettle(tester, find.byKey(const Key('nav-compendium')));
      expect(locationOf(router), AppRoutes.compendium);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), AppRoutes.home);
      expect(find.text('La Mina Perdida'), findsOneWidget);
    });

    testWidgets('inside the campaign, Back returns to the role view and then to Campaigns', (
      tester,
    ) async {
      final router = await pumpRealApp(tester, location: '/', fakes: buildCampaignFakes());
      await tapAndSettle(tester, find.text('La Mina Perdida'));
      expect(locationOf(router), '/campaigns/c1/dm');

      await tapAndSettle(tester, find.byKey(const Key('nav-general')));
      expect(locationOf(router), '/campaigns/c1/general');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/campaigns/c1/dm');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), AppRoutes.home);
      expect(find.byKey(const Key('app-nav-bar')), findsOneWidget);
    });

    testWidgets('every campaign view has the button to Campaigns, also when opened directly', (
      tester,
    ) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/general',
        fakes: buildCampaignFakes(role: CampaignRole.player),
      );
      expect(find.byKey(const Key('campaign-home')), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('nav-player')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), AppRoutes.home);

      await tapAndSettle(tester, find.text('La Mina Perdida'));
      await tapAndSettle(tester, find.byKey(const Key('nav-characters')));
      await tapAndSettle(tester, find.byKey(const Key('campaign-home')));
      expect(locationOf(router), AppRoutes.home);
    });

    testWidgets('the exit to Campaigns is a back arrow with a tooltip', (tester) async {
      final router = await pumpRealApp(tester, location: '/', fakes: buildCampaignFakes());
      await tapAndSettle(tester, find.text('La Mina Perdida'));

      final home = find.byKey(const Key('campaign-home'));
      expect(find.descendant(of: home, matching: find.byType(BackButtonIcon)), findsOneWidget);
      expect(find.byTooltip('Campaigns'), findsOneWidget);
      expect(find.byKey(const Key('campaign-role')), findsOneWidget);
      expect(find.text('DM table'), findsWidgets);

      await tapAndSettle(tester, home);
      expect(locationOf(router), AppRoutes.home);
    });
  });
}
