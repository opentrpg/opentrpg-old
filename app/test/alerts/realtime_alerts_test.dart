import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/dnd5e_events.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';
import '../helpers/character_fakes.dart';
import '../helpers/fake_realtime_hub.dart';
import '../helpers/fakes.dart';
import '../helpers/party_fakes.dart';

typedef _Pumped = ({FakeCharactersRepository characters, FakeRealtimeHub hub, AlertProbe probe});

Future<_Pumped> _pump(
  WidgetTester tester, {
  bool foreground = false,
  CampaignRole role = CampaignRole.player,
}) async {
  final characters = FakeCharactersRepository(
    characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
    isDm: role.isAtLeastDm,
  );
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
    characters: characters,
    messages: FakeMessagesRepository(),
  );
  final hub = FakeRealtimeHub();
  final probe = AlertProbe(foreground: foreground);
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/general',
    fakes: fakes,
    realtime: hub,
    overrides: probe.overrides,
  );
  return (characters: characters, hub: hub, probe: probe);
}

void main() {
  testWidgets('in the background a secret message notifies with a generic body', (tester) async {
    final (characters: _, :hub, :probe) = await _pump(tester);

    hub.emitJson({'type': 'message.received', 'campaignId': 'c1', 'entityId': 'm1'});
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('realtime-notice-message')), findsOneWidget);
    final shown = probe.sink.shown.single;
    expect(shown.title, 'La Mina Perdida');
    expect(shown.body, 'Secret message from the DM');
    expect(shown.secret, isTrue);
    expect(probe.sounds.cues, [AlertCue.message]);
  });

  testWidgets('in the foreground a party rest sounds and notifies with its notice', (tester) async {
    final (characters: _, :hub, :probe) = await _pump(tester, foreground: true);

    hub.emit(const PartyRest(campaignId: 'c1'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('realtime-notice-rest')), findsOneWidget);
    expect(probe.sounds.cues, [AlertCue.rest]);
    expect(probe.sink.shown.single.body, 'The DM has declared a rest');
  });

  testWidgets('a new day plays the soft rest on the quiet channel', (tester) async {
    final (characters: _, :hub, :probe) = await _pump(tester);

    hub.emit(const PartyNewDay(campaignId: 'c1'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('realtime-notice-new-day')), findsOneWidget);
    expect(probe.sink.shown.single.body, 'A new day dawns');
    expect(probe.sounds.cues, [AlertCue.rest]);
  });

  testWidgets('levelUp.granted sent twice to the owner notifies once', (tester) async {
    final (:characters, :hub, :probe) = await _pump(tester);
    characters.setPendingLevelUp('ch1', 4);

    hub.emit(const LevelUpGranted(campaignId: 'c1', characterId: 'ch1'));
    hub.emit(const LevelUpGranted(campaignId: 'c1', characterId: 'ch1'));
    await tester.pumpAndSettle();

    expect(probe.sink.shown.single.body, 'You can go up to level 4!');
    expect(probe.sounds.cues, [AlertCue.levelUp]);
  });

  testWidgets('a resolved request notifies the requester with its notice text', (tester) async {
    final (:characters, :hub, :probe) = await _pump(tester);
    characters.requests.add(
      makeChangeRequest(id: 'cr9', requestedByUserId: 'u1', status: 'Approved'),
    );

    hub.emitJson({
      'type': 'changeRequest.resolved',
      'campaignId': 'c1',
      'characterId': 'ch1',
      'entityId': 'cr9',
    });
    await tester.pumpAndSettle();

    expect(probe.sink.shown.single.body, contains('accepted your request'));
    expect(probe.sounds.cues, [AlertCue.approved]);
  });

  testWidgets('events the DM causes raise nothing on the DM device', (tester) async {
    final (characters: _, :hub, :probe) = await _pump(tester, role: CampaignRole.dm);

    hub.emit(const PartyRest(campaignId: 'c1'));
    hub.emit(const MessageReceived(campaignId: 'c1'));
    hub.emitJson({'type': 'levelUp.completed', 'campaignId': 'c1', 'characterId': 'ch1'});
    hub.emitJson({'type': 'restRequest.updated', 'campaignId': 'c1', 'entityId': 'rr1'});
    await tester.pumpAndSettle();

    expect(probe.sink.shown, isEmpty);
    expect(probe.sounds.played, isEmpty);
  });

  test('levelUp.completed is parsed into its 5e client class', () {
    final event = dnd5eEventOf(
      CampaignEvent.fromJson({
        'type': 'levelUp.completed',
        'campaignId': 'c1',
        'characterId': 'ch1',
      }),
    );

    expect(event, isA<LevelUpCompleted>());
    expect(event.characterId, 'ch1');
  });
}
