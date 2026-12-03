import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKeyAndSettle(WidgetTester tester, String key) =>
    tapAndSettle(tester, find.byKey(Key(key)));

Future<
  ({AppFakes fakes, FakeCharactersRepository characters, FakeRealtimeHub hub, GoRouter router})
>
pumpPlayerSession(
  WidgetTester tester, {
  Map<String, dynamic>? character,
  String location = '/campaigns/c1/player',
}) async {
  final characters = FakeCharactersRepository(
    characters: [character ?? makeCharacterJson(status: 'Active', combat: makeCombatJson())],
  );
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: characters,
  );
  final hub = FakeRealtimeHub();
  final router = await pumpRealApp(tester, location: location, fakes: fakes, realtime: hub);
  return (fakes: fakes, characters: characters, hub: hub, router: router);
}

Future<AppFakes> pumpDmTable(
  WidgetTester tester, {
  FakePartyRepository? party,
  FakeRestRequestsRepository? restRequests,
  FakeCharactersRepository? characters,
}) async {
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
    characters: characters,
    party:
        party ??
        FakePartyRepository(
          members: [
            makePartyMember(),
            makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2', classIndex: 'wizard'),
          ],
        ),
    restRequests: restRequests,
  );
  await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes);
  return fakes;
}
