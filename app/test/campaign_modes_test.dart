import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/campaigns/ui/general/campaign_section_page.dart';

import 'helpers/app_pump.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('campaignModeRedirect', () {
    test('a campaign with no known role opens the Campaign view', () {
      expect(campaignModeRedirect(null, '/campaigns/c1'), '/campaigns/c1/general');
      expect(AppRoutes.campaign('c1'), '/campaigns/c1');
      expect(AppRoutes.campaignGeneralView('c1'), '/campaigns/c1/general');
      expect(AppRoutes.campaignCharactersView('c1'), '/campaigns/c1/characters');
      expect(
        AppRoutes.campaignSection('c1', CampaignSection.characters),
        '/campaigns/c1/characters',
      );
    });

    test('the campaign opens in the role view', () {
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/'), '/campaigns/c1/player');
      expect(campaignModeRedirect(CampaignRole.dm, '/campaigns/c1'), '/campaigns/c1/dm');
      expect(campaignModeRedirect(CampaignRole.owner, '/campaigns/c1'), '/campaigns/c1/dm');
    });

    test('a player does not enter the DM table', () {
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/dm'), '/campaigns/c1/player');
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/player'), isNull);
    });

    test('DM and owner do not enter My session', () {
      expect(campaignModeRedirect(CampaignRole.dm, '/campaigns/c1/player'), '/campaigns/c1/dm');
      expect(campaignModeRedirect(CampaignRole.owner, '/campaigns/c1/player'), '/campaigns/c1/dm');
      expect(campaignModeRedirect(CampaignRole.dm, '/campaigns/c1/dm'), isNull);
      expect(campaignModeRedirect(CampaignRole.owner, '/campaigns/c1/dm'), isNull);
    });

    test('no redirect without a known role or outside the modes', () {
      expect(campaignModeRedirect(null, '/campaigns/c1/dm'), isNull);
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/general'), isNull);
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/characters'), isNull);
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/general/lore'), isNull);
      expect(campaignModeRedirect(CampaignRole.player, '/campaigns/c1/lore/l1'), isNull);
      expect(campaignModeRedirect(CampaignRole.player, '/characters/ch1'), isNull);
      expect(campaignIdOf('/campaigns/c9/dm'), 'c9');
      expect(campaignIdOf('/compendium'), isNull);
    });
  });

  group('campaign shell', () {
    testWidgets('a player is redirected away from /dm and sees My session', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(role: CampaignRole.player),
      );

      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('nav-general')), findsOneWidget);
      expect(find.byKey(const Key('nav-characters')), findsOneWidget);
      expect(find.byKey(const Key('nav-player')), findsOneWidget);
      expect(find.byKey(const Key('nav-dm')), findsNothing);
      expect(find.byKey(const Key('dm-session')), findsNothing);
    });

    testWidgets('a DM is redirected away from /player and sees the DM table', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/campaigns/c1/player',
        fakes: buildCampaignFakes(role: CampaignRole.dm),
      );

      expect(locationOf(router), '/campaigns/c1/dm');
      expect(find.byKey(const Key('nav-dm')), findsOneWidget);
      expect(find.byKey(const Key('nav-player')), findsNothing);
      expect(find.byKey(const Key('dm-session')), findsOneWidget);
    });

    testWidgets('the bar shows the name, the realtime slot and the sections', (tester) async {
      await pumpRealApp(tester, location: '/campaigns/c1/general', fakes: buildCampaignFakes());

      expect(find.byKey(const Key('campaign-title')), findsOneWidget);
      expect(find.byKey(const Key('realtime-status')), findsOneWidget);
      for (final section in CampaignSection.values) {
        if (section == CampaignSection.characters) continue;
        expect(find.byKey(Key('general-${section.path}')), findsOneWidget);
      }
      expect(find.byKey(const Key('general-characters')), findsNothing);
    });
  });
}
