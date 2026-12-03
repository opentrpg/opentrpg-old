import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/session/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

class CountingCharacters extends FakeCharactersRepository {
  CountingCharacters({super.characters, super.isDm});

  final List<String> reads = [];
  final List<String> summaryReads = [];
  int listReads = 0;

  @override
  Future<CharacterDetail> get(String id) {
    reads.add(id);
    return super.get(id);
  }

  @override
  Future<List<CharacterSummary>> listByCampaign(String campaignId) {
    listReads++;
    return super.listByCampaign(campaignId);
  }

  @override
  Future<CharacterSummary> summary(String campaignId, String id) {
    summaryReads.add(id);
    return super.summary(campaignId, id);
  }
}

class CountingStash extends FakeStashRepository {
  int reads = 0;

  @override
  Future<PartyStash> get(String campaignId) {
    reads++;
    return super.get(campaignId);
  }
}

class OfflineConnectivity extends ConnectivityController {
  @override
  ConnectivityStatus build() => const ConnectivityStatus(hasNetwork: false);
}

class FailedRequestConnectivity extends ConnectivityController {
  @override
  ConnectivityStatus build() => const ConnectivityStatus(lastRequestFailed: true);
}

DirectMessage directMessage(String id) =>
    DirectMessage(id: id, campaignId: 'c1', characterId: 'ch1', body: 'Cuidado con el posadero');

CharacterUpdated characterUpdated({String campaignId = 'c1', String? characterId = 'ch1'}) =>
    CharacterUpdated(campaignId: campaignId, characterId: characterId);

typedef RealtimePumped = ({
  FakeRealtimeHub hub,
  CountingCharacters characters,
  CountingStash stash,
  GoRouter router,
});

Future<RealtimePumped> pumpRealtimeShell(
  WidgetTester tester, {
  CampaignRole role = CampaignRole.player,
  String location = '/campaigns/c1/player',
  FakeRealtimeHub? hub,
  FakeMessagesRepository? messages,
  bool offline = false,
  bool lastRequestFailed = false,
  List<Map<String, dynamic>>? party,
}) async {
  final realtime = hub ?? FakeRealtimeHub();
  final characters = CountingCharacters(
    characters: party ?? [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
    isDm: role.isAtLeastDm,
  );
  final stash = CountingStash();
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
    characters: characters,
    stash: stash,
    messages: messages,
  );
  final router = await pumpRealApp(
    tester,
    location: location,
    fakes: fakes,
    realtime: realtime,
    overrides: [
      if (offline) connectivityProvider.overrideWith(OfflineConnectivity.new),
      if (lastRequestFailed) connectivityProvider.overrideWith(FailedRequestConnectivity.new),
    ],
  );
  return (hub: realtime, characters: characters, stash: stash, router: router);
}
