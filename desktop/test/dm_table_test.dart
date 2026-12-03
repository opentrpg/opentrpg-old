import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/fakes.dart';
import '../../app/test/helpers/party_fakes.dart';
import '../../app/test/helpers/session_fakes.dart';

AppFakes _fakes(FakePartyRepository party, {FakeSessionsRepository? sessions}) => AppFakes(
  campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
  party: party,
  restRequests: FakeRestRequestsRepository(requests: [makeRestRequest()]),
  sessions: sessions,
);

FakePartyRepository _party() => FakePartyRepository(
  members: [
    makePartyMember(),
    makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2', classIndex: 'wizard'),
  ],
);

Finder _inColumn(String column, Finder finder) =>
    find.descendant(of: find.byKey(Key(column)), matching: finder);

void main() {
  const desktop = Size(1400, 900);

  testWidgets('at 1400 dp the DM table goes in two columns', (tester) async {
    await pumpRealApp(tester, location: '/campaigns/c1/dm', size: desktop, fakes: _fakes(_party()));

    expect(find.byKey(const Key('campaign-mode-rail')), findsOneWidget);
    expect(find.byKey(const Key('dm-session-columns')), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('dm-pending'))), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('party-roster'))), findsOneWidget);
    expect(_inColumn('dm-column-right', find.byKey(const Key('dm-action-grid'))), findsOneWidget);
    expect(_inColumn('dm-column-right', find.byKey(const Key('dm-shops'))), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('dm-shops'))), findsNothing);
  });

  testWidgets('"Next session" aligns with the other cards of the right column', (tester) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      size: desktop,
      fakes: _fakes(
        _party(),
        sessions: FakeSessionsRepository(sessions: [makeSession()], isDm: true),
      ),
    );
    final card = _inColumn('dm-column-right', find.byKey(const Key('next-session-card')));
    await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    Rect surface(Finder of) =>
        tester.getRect(find.descendant(of: of, matching: find.byType(Material)).first);
    final next = surface(card);
    final shops = surface(find.byKey(const Key('dm-shops')));
    expect(next.left, shops.left);
    expect(next.right, shops.right);
    expect(next.top - shops.bottom, inInclusiveRange(0, 16));
  });

  testWidgets('the party selection applies to the actions of the other column', (tester) async {
    final party = _party();
    await pumpRealApp(tester, location: '/campaigns/c1/dm', size: desktop, fakes: _fakes(party));

    await tester.tap(find.byKey(const Key('party-select-ch2')));
    await tester.pumpAndSettle();
    expect(_inColumn('dm-column-right', find.text('Short rest (1)')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dm-short-rest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();
    expect(party.rests.single.kind, PartyRestKind.short);
    expect(party.rests.single.characterIds, ['ch2']);
  });

  testWidgets('at 900 dp it is still a single column', (tester) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      size: const Size(900, 1400),
      fakes: _fakes(_party()),
    );
    expect(find.byKey(const Key('campaign-mode-rail')), findsOneWidget);
    expect(find.byKey(const Key('dm-session-columns')), findsNothing);
    expect(find.byKey(const Key('dm-session')), findsOneWidget);
  });
}
