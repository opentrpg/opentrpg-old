import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart';

// The fakes and the real-app pump of the Android host's tests: the desktop
// shares them instead of copying them.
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

/// Phase 42: the "Mesa del DM" of the desktop is the same screen in two
/// columns. "Por aprobar" and "Grupo" on the left; the party actions, the loot
/// and the shops on the right, still sharing the selection of the roster.
void main() {
  const desktop = Size(1400, 900);

  testWidgets('a 1400 dp la mesa del DM va en dos columnas', (tester) async {
    await pumpRealApp(tester, location: '/campaigns/c1/dm', size: desktop, fakes: _fakes(_party()));

    expect(find.byKey(const Key('campaign-mode-rail')), findsOneWidget);
    expect(find.byKey(const Key('dm-session-columns')), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('dm-pending'))), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('party-roster'))), findsOneWidget);
    expect(_inColumn('dm-column-right', find.byKey(const Key('dm-action-grid'))), findsOneWidget);
    expect(_inColumn('dm-column-right', find.byKey(const Key('dm-shops'))), findsOneWidget);
    expect(_inColumn('dm-column-left', find.byKey(const Key('dm-shops'))), findsNothing);
  });

  testWidgets('"Próxima sesión" se alinea con las demás tarjetas de la columna derecha', (
    tester,
  ) async {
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
    // The surfaces, without the margins of the cards.
    Rect surface(Finder of) =>
        tester.getRect(find.descendant(of: of, matching: find.byType(Material)).first);
    final next = surface(card);
    final shops = surface(find.byKey(const Key('dm-shops')));
    expect(next.left, shops.left);
    expect(next.right, shops.right);
    expect(next.top - shops.bottom, inInclusiveRange(0, 16));
  });

  testWidgets('la selección del grupo vale para las acciones de la otra columna', (tester) async {
    final party = _party();
    await pumpRealApp(tester, location: '/campaigns/c1/dm', size: desktop, fakes: _fakes(party));

    await tester.tap(find.byKey(const Key('party-select-ch2')));
    await tester.pumpAndSettle();
    expect(_inColumn('dm-column-right', find.text('Descanso corto (1)')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dm-short-rest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();
    expect(party.rests.single.kind, PartyRestKind.short);
    expect(party.rests.single.characterIds, ['ch2']);
  });

  testWidgets('a 900 dp sigue siendo una sola columna', (tester) async {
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
