import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'campaign_modes_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/party_fakes.dart';

FakePartyRepository _party() => FakePartyRepository(
  members: [
    makePartyMember(id: 'npc1', name: 'Guardia', ownerUserId: null),
    makePartyMember(),
    makePartyMember(id: 'npc2', name: 'Posadera', ownerUserId: null),
    makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2', classIndex: 'wizard'),
  ],
);

void main() {
  testWidgets('the DM table keeps the NPCs behind a link and a selected NPC still gets a level', (
    tester,
  ) async {
    final party = _party();
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      fakes: buildCampaignFakes(party: party),
    );

    expect(find.byKey(const Key('party-member-ch1')), findsOneWidget);
    expect(find.byKey(const Key('party-member-ch2')), findsOneWidget);
    expect(find.byKey(const Key('party-member-npc1')), findsNothing);
    expect(find.text('NPCs (2)'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('party-npcs-toggle')));
    expect(find.byKey(const Key('party-npc-roster')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('party-roster'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('party-npc-roster'))).dy),
    );
    await tapAndSettle(tester, find.byKey(const Key('party-select-npc2')));
    await tapAndSettle(tester, find.byKey(const Key('party-grant-level')));
    expect(find.textContaining('Grant the next level to Posadera?'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm-action')));

    expect(party.grants, [
      ['npc2'],
    ]);

    await tapAndSettle(tester, find.byKey(const Key('party-npcs-toggle')));
    expect(find.byKey(const Key('party-npc-roster')), findsNothing);
  });

  testWidgets('the secret message never offers an NPC, even a selected one', (tester) async {
    final messages = FakeMessagesRepository();
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      fakes: buildCampaignFakes(party: _party(), messages: messages),
    );

    await tapAndSettle(tester, find.byKey(const Key('party-npcs-toggle')));
    await tapAndSettle(tester, find.byKey(const Key('party-select-npc1')));
    await tapAndSettle(tester, find.byKey(const Key('party-select-ch2')));
    await tapAndSettle(tester, find.byKey(const Key('dm-message')));

    expect(
      find.descendant(
        of: find.byKey(const Key('message-target-ch2')),
        matching: find.text('Wizard 3'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('message-target-npc1')), findsNothing);
    expect(find.byKey(const Key('message-target-npc2')), findsNothing);
    await tester.enterText(find.byKey(const Key('message-body')), 'Algo se mueve.');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('message-send')));

    expect(messages.sent.single.characterIds, ['ch2']);
  });
}
