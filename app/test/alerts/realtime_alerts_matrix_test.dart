import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';
import '../helpers/character_fakes.dart';
import '../helpers/encounter_fakes.dart';
import '../helpers/fake_realtime_hub.dart';
import '../helpers/fakes.dart';
import '../helpers/item_fakes.dart';
import '../helpers/party_fakes.dart';
import '../helpers/session_fakes.dart';

final _at = DateTime.utc(2026, 12, 4, 20);

typedef _Pumped = ({AppFakes fakes, FakeRealtimeHub hub, AlertProbe probe});

Future<_Pumped> _pump(
  WidgetTester tester, {
  bool foreground = false,
  CampaignRole role = CampaignRole.player,
  FakeEncounterRepository? encounter,
}) async {
  final inventory = FakeInventoryRepository();
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
    characters: FakeCharactersRepository(
      characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
      isDm: role.isAtLeastDm,
    ),
    inventory: inventory,
    shops: FakeShopsRepository(
      inventory: inventory,
      shops: [const Shop(id: 's1', name: 'The Gilded Anvil')],
    ),
    sessions: FakeSessionsRepository(sessions: [cloneSession(makeSession(), startedAt: _at)]),
    restRequests: FakeRestRequestsRepository(),
  );
  final hub = FakeRealtimeHub();
  final probe = AlertProbe(foreground: foreground);
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/general',
    fakes: fakes,
    realtime: hub,
    overrides: [
      ...probe.overrides,
      encounterRepositoryProvider.overrideWithValue(encounter ?? FakeEncounterRepository()),
    ],
  );
  return (fakes: fakes, hub: hub, probe: probe);
}

void main() {
  testWidgets('your turn sounds and notifies only in the background, without a notice', (
    tester,
  ) async {
    final encounter = FakeEncounterRepository(
      combatants: [makeCharacterCombatant(id: 'p1', name: 'Thorin', ownerUserId: 'u1')],
      activeId: 'p1',
      round: 2,
    );
    final (fakes: _, :hub, :probe) = await _pump(tester, encounter: encounter);

    hub.emitJson({'type': 'encounter.updated', 'campaignId': 'c1'});
    await tester.pumpAndSettle();
    hub.emitJson({'type': 'encounter.updated', 'campaignId': 'c1'});
    await tester.pumpAndSettle();

    expect(probe.sounds.cues, [AlertCue.turn]);
    expect(probe.sink.shown.single.body, "Thorin's turn");
    expect(find.byKey(const Key('realtime-notice-turn')), findsNothing);
  });

  testWidgets('the session start plays the activation for the players', (tester) async {
    final (fakes: _, :hub, :probe) = await _pump(tester, foreground: true);

    hub.emitJson({
      'type': 'session.updated',
      'campaignId': 'c1',
      'entityId': 's1',
      'at': _at.toIso8601String(),
    });
    await tester.pumpAndSettle();

    expect(probe.sounds.cues, [AlertCue.activation]);
    expect(probe.sink.shown.single.body, 'The session has started');
    expect(find.byKey(const Key('realtime-notice-session-started')), findsOneWidget);
  });

  testWidgets('a shop that opens sounds once, a purchase in it does not', (tester) async {
    final (:fakes, :hub, :probe) = await _pump(tester);
    fakes.shops.replaceShop(const Shop(id: 's1', name: 'The Gilded Anvil', isOpen: true));

    hub.emitJson({'type': 'shop.updated', 'campaignId': 'c1', 'entityId': 's1'});
    await tester.pumpAndSettle();
    probe.now = probe.now.add(const Duration(minutes: 1));
    hub.emitJson({'type': 'shop.updated', 'campaignId': 'c1', 'entityId': 's1'});
    await tester.pumpAndSettle();

    expect(probe.sounds.cues, [AlertCue.shop]);
    expect(probe.sink.shown.single.body, 'The Gilded Anvil is open');
  });

  testWidgets('a rest the DM approves sounds approved for its owner', (tester) async {
    final (:fakes, :hub, :probe) = await _pump(tester, foreground: true);
    fakes.restRequests.resolved['rr1'] = makeRestRequest(status: 'Approved');

    hub.emitJson({'type': 'restRequest.updated', 'campaignId': 'c1', 'entityId': 'rr1'});
    await tester.pumpAndSettle();

    expect(probe.sounds.cues, [AlertCue.approved]);
    expect(probe.sink.shown, isEmpty);
    expect(find.byKey(const Key('realtime-notice-rest-resolved')), findsOneWidget);
  });

  testWidgets('a new request reaches the DM as a sound and, hidden, a notification', (
    tester,
  ) async {
    final (:fakes, :hub, :probe) = await _pump(tester, role: CampaignRole.dm);
    fakes.restRequests.requests.add(makeRestRequest(requestedAt: _at));

    hub.emitJson({
      'type': 'restRequest.updated',
      'campaignId': 'c1',
      'entityId': 'rr1',
      'at': _at.toIso8601String(),
    });
    await tester.pumpAndSettle();

    expect(probe.sounds.cues, [AlertCue.request]);
    expect(probe.sink.shown.single.body, 'Thorin is waiting for your approval');
  });

  testWidgets('the removal goes home with the campaign name and no sound', (tester) async {
    final (fakes: _, :hub, :probe) = await _pump(tester, foreground: true);

    hub.emitJson({'type': 'membership.removed', 'campaignId': 'c1'});
    await tester.pumpAndSettle();

    expect(find.text('You are no longer part of La Mina Perdida'), findsOneWidget);
    expect(probe.sounds.played, isEmpty);
    expect(probe.sink.shown.single.body, 'You are no longer part of La Mina Perdida');
  });
}
