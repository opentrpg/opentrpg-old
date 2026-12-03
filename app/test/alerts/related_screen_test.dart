import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/change_requests/ui/change_requests_page.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';
import '../helpers/character_fakes.dart';
import '../helpers/encounter_fakes.dart';
import '../helpers/fake_realtime_hub.dart';
import '../helpers/fakes.dart';

Future<(FakeCharactersRepository, FakeRealtimeHub, AlertProbe)> _pump(
  WidgetTester tester, [
  String? location,
]) async {
  final characters = FakeCharactersRepository(
    characters: [makeCharacterJson(status: 'Active')],
    isDm: true,
  );
  final hub = FakeRealtimeHub();
  final probe = AlertProbe();
  final router = await pumpRealApp(
    tester,
    location: '/campaigns/c1/general',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]),
      characters: characters,
    ),
    realtime: hub,
    overrides: probe.overrides,
  );
  if (location != null) {
    router.push(location).ignore();
    await tester.pumpAndSettle();
  }
  return (characters, hub, probe);
}

Future<void> _request(
  WidgetTester tester,
  FakeCharactersRepository characters,
  FakeRealtimeHub hub, [
  String id = 'cr5',
]) async {
  characters.requests.add(makeChangeRequest(id: id));
  hub.emitJson({'type': 'changeRequest.updated', 'campaignId': 'c1', 'entityId': id});
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a request sounds for the DM on another screen', (tester) async {
    final (characters, hub, probe) = await _pump(tester);

    await _request(tester, characters, hub);

    expect(probe.sounds.cues, [AlertCue.request]);
    expect(probe.sink.shown, isEmpty);
  });

  testWidgets('with the approvals open a new request stays silent', (tester) async {
    final (characters, hub, probe) = await _pump(tester, '/campaigns/c1/change-requests');

    expect(find.byType(ChangeRequestsPage), findsOneWidget);
    await _request(tester, characters, hub, 'cr5');
    expect(probe.sounds.played, isEmpty);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _request(tester, characters, hub, 'cr6');
    expect(probe.sounds.cues, [AlertCue.request]);
  });

  for (final (location, cues) in [
    ('/campaigns/c1/player', <AlertCue>[]),
    ('/campaigns/c1/general', [AlertCue.turn]),
  ]) {
    testWidgets('your turn with $location open plays $cues', (tester) async {
      final hub = FakeRealtimeHub();
      final probe = AlertProbe();
      await pumpRealApp(
        tester,
        location: location,
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
          characters: FakeCharactersRepository(
            characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
          ),
        ),
        realtime: hub,
        overrides: [
          ...probe.overrides,
          encounterRepositoryProvider.overrideWithValue(
            FakeEncounterRepository(
              combatants: [makeCharacterCombatant(id: 'p1', name: 'Thorin', ownerUserId: 'u1')],
              activeId: 'p1',
            ),
          ),
        ],
      );

      hub.emitJson({'type': 'encounter.updated', 'campaignId': 'c1'});
      await tester.pumpAndSettle();

      expect(probe.sounds.cues, cues);
      expect(probe.sink.shown, isEmpty);
    });
  }
}
