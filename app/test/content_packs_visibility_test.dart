import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fake_realtime_hub.dart';

void main() {
  group('campaign content visibility', () {
    testWidgets('a player does not see the section in Settings', (tester) async {
      await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        role: CampaignRole.player,
      );

      expect(find.byKey(const Key('section-settings')), findsOneWidget);
      expect(find.byKey(const Key('campaign-packs')), findsNothing);
    });

    testWidgets('a player sees the packs in Content, read-only', (tester) async {
      await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/content',
        role: CampaignRole.player,
        packs: const [srdCampaignPack, examplePack, bestiaryPack],
        enabled: {examplePackId},
      );

      await tapByKey(tester, 'content-packs-expander');

      expect(find.byKey(const Key('campaign-packs')), findsOneWidget);
      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.byKey(const Key('campaign-pack-$examplePackId-on')), findsOneWidget);
      expect(find.byKey(const Key('campaign-pack-$bestiaryPackId-off')), findsOneWidget);
      expect(find.text('Versión 0.3.0 · Desactivado'), findsOneWidget);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);
    });

    testWidgets('a DM does not see the list in Content (managed in Settings)', (tester) async {
      await pumpPackApp(tester, location: '/campaigns/c1/general/content', role: CampaignRole.dm);

      expect(find.byKey(const Key('content-packs-expander')), findsNothing);
    });

    testWidgets('campaign.updated reloads the campaign packs', (tester) async {
      final hub = FakeRealtimeHub();
      final (:packs, catalog: _, router: _) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/content',
        role: CampaignRole.player,
        hub: hub,
      );
      await tapByKey(tester, 'content-packs-expander');
      expect(find.byKey(const Key('campaign-pack-$examplePackId-off')), findsOneWidget);

      packs.enabled['c1'] = {examplePackId};
      hub.emitJson({'type': 'campaign.updated', 'campaignId': 'c1'});
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('campaign-pack-$examplePackId-on')), findsOneWidget);
    });

    test('campaign.updated is a core event', () {
      final event = CampaignEvent.fromJson({'type': 'campaign.updated', 'campaignId': 'c1'});
      expect(event, isA<CampaignUpdated>());
    });
  });
}
