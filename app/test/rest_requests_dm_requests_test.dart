import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'rest_requests_fixtures.dart';

void main() {
  group('DM table · requests', () {
    testWidgets('lists the requested rests with name, kind, dice and age', (tester) async {
      final restRequests = FakeRestRequestsRepository(
        requests: [
          makeRestRequest(requestedAt: DateTime.now().subtract(const Duration(minutes: 5))),
          makeRestRequest(
            id: 'rr2',
            characterId: 'ch2',
            characterName: 'Elara',
            kind: 'long',
            hitDice: const {},
            requestedAt: DateTime.now().subtract(const Duration(minutes: 20)),
          ),
        ],
      );
      await pumpDmTable(tester, restRequests: restRequests);

      expect(find.byKey(const Key('dm-pending')), findsOneWidget);
      expect(find.text('Pending approval'), findsOneWidget);
      expect(find.text('short rest (2 dice) · 5 min ago'), findsOneWidget);
      expect(find.text('long rest · 20 min ago'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('rest-petition-rr1')),
          matching: find.text('Thorin'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('dm-change-requests')), findsNothing);
      expect(find.byKey(const Key('dm-pending-all')), findsNothing);
    });

    testWidgets('with nothing to approve the section does not appear', (tester) async {
      await pumpDmTable(tester);
      expect(find.byKey(const Key('dm-pending')), findsNothing);
      expect(find.byKey(const Key('party-roster')), findsOneWidget);
    });

    testWidgets('Approve calls the repository and the row disappears', (tester) async {
      final restRequests = FakeRestRequestsRepository(requests: [makeRestRequest()]);
      await pumpDmTable(tester, restRequests: restRequests);

      await tapKeyAndSettle(tester, 'rest-approve-rr1');

      expect(restRequests.approved, ['rr1']);
      expect(find.byKey(const Key('rest-petition-rr1')), findsNothing);
      expect(find.text('Rest approved for Thorin.'), findsOneWidget);
    });

    testWidgets('Reject calls the repository', (tester) async {
      final restRequests = FakeRestRequestsRepository(requests: [makeRestRequest()]);
      await pumpDmTable(tester, restRequests: restRequests);

      await tapKeyAndSettle(tester, 'rest-review-rr1');
      await tapKeyAndSettle(tester, 'rest-reject-rr1');

      expect(restRequests.rejected, [(id: 'rr1', comment: null)]);
      expect(find.byKey(const Key('rest-petition-rr1')), findsNothing);
    });

    testWidgets('restRequest.updated reloads the requests', (tester) async {
      final restRequests = FakeRestRequestsRepository();
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
        party: FakePartyRepository(members: [makePartyMember()]),
        restRequests: restRequests,
      );
      final hub = FakeRealtimeHub();
      await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes, realtime: hub);
      expect(find.byKey(const Key('rest-petition-rr1')), findsNothing);

      restRequests.requests.add(makeRestRequest());
      hub.emit(const RestRequestUpdated(campaignId: 'c1', characterId: 'ch1', entityId: 'rr1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rest-petition-rr1')), findsOneWidget);
    });

    testWidgets(
      'a character sent for approval while the table could not connect shows once it does',
      (tester) async {
        final characters = FakeCharactersRepository(
          isDm: true,
          characters: [makeCharacterJson(status: 'Draft')],
        );
        final hub = FakeRealtimeHub(failConnect: true);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/dm',
          realtime: hub,
          fakes: AppFakes(
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(myRole: CampaignRole.owner)],
            ),
            characters: characters,
            party: FakePartyRepository(members: const []),
          ),
        );
        expect(find.byKey(const Key('dm-pending')), findsNothing);

        characters.requests.add(makeChangeRequest(type: 'Activate', payload: const {}));
        hub.failConnect = false;
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('pending-change-cr1')), findsOneWidget);
        expect(find.byKey(const Key('pending-approve-cr1')), findsOneWidget);
      },
    );
  });
}
