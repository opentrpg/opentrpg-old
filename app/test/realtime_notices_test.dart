import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/dnd5e_events.dart';

import 'helpers/character_fakes.dart';
import 'helpers/party_fakes.dart';
import 'realtime_fixtures.dart';

void main() {
  group('events', () {
    testWidgets('character.updated reloads the character sheet', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(tester);
      final reads = characters.reads.where((id) => id == 'ch1').length;
      expect(reads, greaterThan(0));

      hub.emit(characterUpdated());
      await tester.pumpAndSettle();

      expect(characters.reads.where((id) => id == 'ch1').length, reads + 1);
    });

    testWidgets('events of another campaign are ignored', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(tester);
      final reads = characters.reads.length;

      hub.emit(characterUpdated(campaignId: 'c2'));
      await tester.pumpAndSettle();

      expect(characters.reads.length, reads);
    });

    testWidgets('message.received notifies the player and updates the unread counter', (
      tester,
    ) async {
      final messages = FakeMessagesRepository();
      final (:hub, characters: _, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        messages: messages,
      );
      Badge badge() => tester.widget<Badge>(find.byKey(const Key('nav-player-badge')));
      expect(badge().isLabelVisible, isFalse);

      messages.messages.add(directMessage('m1'));
      hub.emitJson({'type': 'message.received', 'campaignId': 'c1', 'entityId': 'm1'});
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-message')), findsOneWidget);
      expect(find.text('Message from the DM'), findsOneWidget);
      expect(badge().isLabelVisible, isTrue);
    });

    testWidgets('party.rest notifies the player and reloads the sheet', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(tester);
      final reads = characters.reads.length;

      hub.emit(const PartyRest(campaignId: 'c1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-rest')), findsOneWidget);
      expect(find.text('The DM has declared a rest'), findsOneWidget);
      expect(characters.reads.length, greaterThan(reads));
    });

    testWidgets('changeRequest.resolved notifies the requester and goes to the sheet', (
      tester,
    ) async {
      final (:hub, :characters, stash: _, :router) = await pumpRealtimeShell(tester);
      characters.requests.add(
        makeChangeRequest(
          id: 'cr9',
          requestedByUserId: 'u1',
          status: 'Rejected',
          type: 'EditSheet',
          comment: 'Demasiado',
        ),
      );

      hub.emitJson({
        'type': 'changeRequest.resolved',
        'campaignId': 'c1',
        'characterId': 'ch1',
        'entityId': 'cr9',
      });
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-request-resolved')), findsOneWidget);
      expect(
        find.text('The DM rejected your request (sheet edit) for Thorin: Demasiado'),
        findsOneWidget,
      );

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/characters/ch1');
    });

    testWidgets('the DM gets no notices of their own actions', (tester) async {
      final (:hub, characters: _, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        role: CampaignRole.dm,
        location: '/campaigns/c1/dm',
      );

      hub.emit(const PartyRest(campaignId: 'c1'));
      hub.emit(const MessageReceived(campaignId: 'c1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-rest')), findsNothing);
      expect(find.byKey(const Key('realtime-notice-message')), findsNothing);
    });

    testWidgets('party.stash.updated reloads the party stash', (tester) async {
      final (:hub, :stash, characters: _, router: _) = await pumpRealtimeShell(
        tester,
        role: CampaignRole.dm,
        location: '/campaigns/c1/dm',
      );
      final reads = stash.reads;

      hub.emit(const PartyStashUpdated(campaignId: 'c1'));
      await tester.pumpAndSettle();

      expect(stash.reads, greaterThan(reads));
    });
  });
}
