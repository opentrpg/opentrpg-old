import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import 'encounter_fixtures.dart';
import 'helpers/encounter_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'player_session_fixtures.dart';

GoldReason? goldOf(WidgetTester tester, Finder finder) => tester
    .widgetList<ReservedGold>(find.ancestor(of: finder, matching: find.byType(ReservedGold)))
    .firstOrNull
    ?.reason;

void main() {
  testWidgets('the DM sees the missing initiatives in gold', (tester) async {
    await pumpEncounter(
      tester,
      encounter: FakeEncounterRepository(
        combatants: [
          makeCreatureCombatant(id: 'g1', initiative: 14),
          makeCreatureCombatant(id: 'g2', name: 'Goblin 2'),
          makeCharacterCombatant(id: 'mirela', name: 'Mirela'),
        ],
      ),
    );

    final missing = find.byKey(const Key('combatant-initiative-missing-mirela'));
    expect(goldOf(tester, missing), GoldReason.pending);
    expect(
      goldOf(tester, find.byKey(const Key('combatant-initiative-missing-g2'))),
      GoldReason.pending,
    );
    expect(goldOf(tester, find.byKey(const Key('combatant-waiting-mirela'))), GoldReason.pending);
    expect(find.text('Waiting for their roll'), findsOneWidget);
    expect(find.byKey(const Key('combatant-initiative-missing-g1')), findsNothing);
  });

  testWidgets('a player types their initiative from My session', (tester) async {
    final repository = FakeEncounterRepository(
      combatants: [
        makeCreatureCombatant(id: 'g1', initiative: 14),
        makeCharacterCombatant(id: 'thorin', characterId: 'ch1', name: 'Thorin'),
      ],
    )..ownCharacterIds.add('ch1');
    await pumpPlayerSession(
      tester,
      overrides: [encounterRepositoryProvider.overrideWithValue(repository)],
    );

    expect(find.byKey(const Key('own-initiative-card')), findsOneWidget);
    expect(find.text('Thorin: type your total (d20 +0).'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('own-initiative-field')), '15');
    await tester.pump();
    await tester.tap(find.byKey(const Key('own-initiative-send')));
    await tester.pumpAndSettle();

    expect(repository.combatants.firstWhere((c) => c.id == 'thorin').initiative, 15);
    expect(find.byKey(const Key('own-initiative-card')), findsNothing);
  });

  testWidgets('the card leaves the phone when the initiative arrives in real time', (tester) async {
    final hub = FakeRealtimeHub();
    final repository = FakeEncounterRepository(
      combatants: [
        makeCreatureCombatant(id: 'g1'),
        makeCharacterCombatant(id: 'thorin', characterId: 'ch1', name: 'Thorin'),
      ],
    )..ownCharacterIds.add('ch1');
    await pumpPlayerSession(
      tester,
      overrides: [encounterRepositoryProvider.overrideWithValue(repository)],
      realtime: hub,
    );
    expect(find.byKey(const Key('own-initiative-card')), findsOneWidget);

    await repository.setOwnInitiative('c1', 'thorin', 11);
    hub.emitJson({'type': 'encounter.updated', 'campaignId': 'c1'});
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('own-initiative-card')), findsNothing);
  });

  testWidgets('the card leaves the phone when the fight ends', (tester) async {
    final hub = FakeRealtimeHub();
    final repository = FakeEncounterRepository(
      combatants: [
        makeCreatureCombatant(id: 'g1', initiative: 14),
        makeCharacterCombatant(id: 'thorin', characterId: 'ch1', name: 'Thorin'),
      ],
    )..ownCharacterIds.add('ch1');
    await pumpPlayerSession(
      tester,
      overrides: [encounterRepositoryProvider.overrideWithValue(repository)],
      realtime: hub,
    );
    expect(find.byKey(const Key('own-initiative-card')), findsOneWidget);

    await repository.end('c1');
    hub.emitJson({'type': 'encounter.updated', 'campaignId': 'c1'});
    await tester.pumpAndSettle();

    expect(repository.combatants.single.characterId, 'ch1');
    expect(find.byKey(const Key('own-initiative-card')), findsNothing);
  });
}
