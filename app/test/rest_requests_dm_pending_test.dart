import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/arrow_text.dart';
import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'rest_requests_fixtures.dart';

Future<GoRouter> _pumpDmRouter(
  WidgetTester tester, {
  FakeRestRequestsRepository? restRequests,
  FakeCharactersRepository? characters,
}) => pumpRealApp(
  tester,
  location: '/campaigns/c1/dm',
  fakes: AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
    characters: characters,
    party: FakePartyRepository(members: [makePartyMember()]),
    restRequests: restRequests,
  ),
);

void main() {
  group('DM table · requests', () {
    testWidgets(
      'To approve comes first, with its summary, a single filled button per row and View all',
      (tester) async {
        final characters = FakeCharactersRepository(
          isDm: true,
          characters: [makeCharacterJson(status: 'Active')],
          requests: [
            for (final id in ['cr1', 'cr2', 'cr3'])
              makeChangeRequest(
                id: id,
                payload: {
                  'baseAbilities': {
                    'str': 17,
                    'dex': 14,
                    'con': 13,
                    'int': 10,
                    'wis': 12,
                    'cha': 8,
                  },
                },
                before: {
                  'baseAbilities': {
                    'str': 15,
                    'dex': 14,
                    'con': 13,
                    'int': 10,
                    'wis': 12,
                    'cha': 8,
                  },
                },
              ),
          ],
        );
        final restRequests = FakeRestRequestsRepository(requests: [makeRestRequest()]);
        final router = await _pumpDmRouter(
          tester,
          restRequests: restRequests,
          characters: characters,
        );

        final pending = find.byKey(const Key('dm-pending'));
        final roster = find.byKey(const Key('party-roster'));
        expect(tester.getTopLeft(pending).dy, lessThan(tester.getTopLeft(roster).dy));
        expect(find.byKey(const Key('dm-pending-count')), findsOneWidget);
        expect(find.text('4'), findsWidgets);
        expect(find.byKey(const Key('rest-petition-rr1')), findsOneWidget);
        expect(find.byKey(const Key('pending-change-cr1')), findsOneWidget);
        expect(find.byKey(const Key('pending-change-cr2')), findsOneWidget);
        expect(find.byKey(const Key('pending-change-cr3')), findsNothing);
        expect(find.text('Ver todas (4)'), findsOneWidget);
        expect(find.text('Ver solicitudes de cambio (3)'), findsOneWidget);
        await tapKeyAndSettle(tester, 'dm-pending-all');
        expect(find.byKey(const Key('pending-change-cr3')), findsOneWidget);
        await tapKeyAndSettle(tester, 'dm-pending-all');
        expect(find.byKey(const Key('pending-change-cr3')), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key('pending-change-cr1')),
            matching: findArrowText('Fuerza 15 (+2) → 17 (+3)'),
          ),
          findsOneWidget,
        );
        for (final row in ['rest-petition-rr1', 'pending-change-cr1', 'pending-change-cr2']) {
          expect(
            find.descendant(of: find.byKey(Key(row)), matching: find.byType(FilledButton)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: find.byKey(Key(row)), matching: find.text('Revisar')),
            findsOneWidget,
          );
        }

        await tapKeyAndSettle(tester, 'pending-approve-cr1');
        expect(characters.approvals.map((a) => a.id), ['cr1']);
        expect(find.byKey(const Key('pending-change-cr1')), findsNothing);
        expect(find.byKey(const Key('pending-change-cr3')), findsOneWidget);

        expect(find.byKey(const Key('dm-pending-all')), findsNothing);
        expect(find.text('Ver solicitudes de cambio (2)'), findsOneWidget);
        await tapKeyAndSettle(tester, 'dm-change-requests');
        expect(locationOf(router), '/campaigns/c1/change-requests');
      },
    );
  });
}
