import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/pulse.dart';
import 'package:opentrpg_core/core/motion/rest_animations.dart';
import 'package:opentrpg_core/core/motion/wax_seal.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/campaigns/ui/general/campaign_section_page.dart';

import 'helpers/app_pump.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

import 'game_motion_fixtures.dart';

void main() {
  group('campaign shell', () {
    testWidgets('the seal beats only with the live connection', (tester) async {
      final hub = FakeRealtimeHub();
      await pumpRealApp(tester, location: '/campaigns/c1', realtime: hub);

      expect(find.byKey(const Key('realtime-status')), findsOneWidget);
      final seal = find.byType(PulseSeal);
      expect(seal, findsOneWidget);
      expect(tester.widget<PulseSeal>(seal).active, isTrue);
      expect(find.descendant(of: seal, matching: find.byType(AppIcon)), findsOneWidget);

      hub.setStatus(RealtimeStatus.reconnecting);
      await tester.pumpAndSettle();
      expect(find.byType(PulseSeal), findsNothing);
      final still = tester.widget<AppIcon>(find.byKey(const Key('realtime-reconnecting')));
      expect(still.icon, AppIcons.seal);

      hub.setStatus(RealtimeStatus.connected);
      await tester.pumpAndSettle();
      expect(find.byType(PulseSeal), findsOneWidget);
    });

    testWidgets('the campaign pages carry grain and the General cards carry glyphs', (
      tester,
    ) async {
      await pumpRealApp(tester, location: '/campaigns/c1/general');

      expect(find.byType(GrainBackground), findsOneWidget);
      for (final section in CampaignSection.values) {
        if (section == CampaignSection.characters) continue;
        final card = find.byKey(Key('general-${section.path}'));
        expect(card, findsOneWidget, reason: section.path);
        final icon = find.descendant(of: card, matching: find.byType(AppIcon));
        expect(icon, findsOneWidget, reason: section.path);
        expect(tester.widget<AppIcon>(icon).icon, section.icon);
        expect(find.descendant(of: card, matching: find.byType(Icon)), findsNothing);
        expect(
          find.descendant(of: card, matching: find.byType(RuneCard)),
          findsOneWidget,
          reason: section.path,
        );
      }
      expect(
        find.descendant(of: find.byKey(const Key('nav-general')), matching: find.byType(AppIcon)),
        findsOneWidget,
      );
    });

    testWidgets('the new message notice carries the seal', (tester) async {
      final (fakes: _, characters: _, :hub) = await motionPumpPlayer(
        tester,
        location: '/campaigns/c1',
      );

      hub.emit(const MessageReceived(campaignId: 'c1', characterId: 'ch1', entityId: 'm9'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-message')), findsOneWidget);
      final icon = tester.widget<AppIcon>(find.byKey(const Key('realtime-notice-message-icon')));
      expect(icon.icon, AppIcons.seal);
    });
  });

  group('approved rests', () {
    testWidgets('the player sees the moon when their long rest is approved', (tester) async {
      final (fakes: _, :characters, :hub) = await motionPumpPlayer(tester);
      await motionTapKey(tester, 'player-subview-detail');
      await motionTapKey(tester, 'rest-request-long');
      await motionTapKey(tester, 'confirm-action');
      expect(find.byKey(const Key('rest-pending')), findsOneWidget);
      expect(find.byType(MoonPass), findsNothing);

      characters.approvePendingRest('ch1', hitPointsCurrent: 28);
      hub.emit(const RestRequestUpdated(campaignId: 'c1', characterId: 'ch1', entityId: 'rr1'));

      expect(
        await motionSeenWithin(tester, find.byKey(const Key('rest-celebration-long'))),
        isTrue,
      );
      expect(find.byType(CampfireBurst), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(MoonPass), findsNothing);
      expect(find.text('Rest approved'), findsOneWidget);
    });

    testWidgets('the DM sees the campfire when approving a short rest', (tester) async {
      final restRequests = FakeRestRequestsRepository(requests: [makeRestRequest()]);
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
        restRequests: restRequests,
      );
      await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes);

      final approve = find.byKey(const Key('rest-approve-rr1'));
      await tester.ensureVisible(approve);
      await tester.pumpAndSettle();
      await tester.tap(approve);

      expect(
        await motionSeenWithin(tester, find.byKey(const Key('rest-celebration-short'))),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(restRequests.approved, ['rr1']);
      expect(find.byType(CampfireBurst), findsNothing);
    });
  });

  group('DM messages', () {
    testWidgets('opening an unread message breaks its seal; a read one does not carry it', (
      tester,
    ) async {
      final messages = FakeMessagesRepository(
        messages: [
          makeMessage(),
          makeMessage(id: 'm2', body: 'Mensaje antiguo', read: true),
        ],
      );
      await motionPumpPlayer(tester, messages: messages);
      await motionTapKey(tester, 'player-subview-detail');

      final unread = find.byKey(const Key('message-m1'));
      final unreadIcon = find.descendant(of: unread, matching: find.byType(AppIcon));
      expect(tester.widget<AppIcon>(unreadIcon).icon, AppIcons.seal);

      await motionTap(tester, unread);
      final seal = find.byKey(const Key('message-seal'));
      expect(seal, findsOneWidget);
      expect(tester.widget<SealBreak>(seal).broken, isTrue);
      expect(find.byKey(const Key('message-body-view')), findsOneWidget);
      await motionTapKey(tester, 'message-close');

      await motionTap(tester, find.byKey(const Key('message-m2')));
      expect(find.byType(SealBreak), findsNothing);
    });
  });
}
