import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'encounter_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/encounter_fakes.dart';
import 'helpers/party_fakes.dart';

void main() {
  testWidgets('Whole party checks the players, leaves the NPCs out and adds them in one request', (
    tester,
  ) async {
    final repository = FakeEncounterRepository(
      combatants: [
        makeCreatureCombatant(id: 'g1', initiative: 12),
        makeCharacterCombatant(id: 'ana', characterId: 'ana', name: 'Ana'),
      ],
    );
    await pumpEncounter(
      tester,
      encounter: repository,
      fakes: AppFakes(
        party: FakePartyRepository(
          members: [
            makePartyMember(id: 'tor', name: 'Tor', ownerUserId: 'u1'),
            makePartyMember(id: 'ana', name: 'Ana', ownerUserId: 'u2'),
            makePartyMember(id: 'mirela', name: 'Mirela', ownerUserId: 'u3'),
            makePartyMember(id: 'neriane', name: 'Neriane', ownerUserId: null),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('encounter-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('encounter-add-group')));
    await tester.pumpAndSettle();

    bool checked(String id) =>
        tester.widget<CheckboxListTile>(find.byKey(Key('group-option-$id'))).value!;
    expect(checked('tor'), isTrue);
    expect(checked('mirela'), isTrue);
    expect(checked('neriane'), isFalse);
    expect(find.byKey(const Key('group-option-ortiga')), findsNothing);
    expect(find.text('NPC'), findsOneWidget);
    final before = tester.getTopLeft(find.byKey(const Key('group-option-mirela')));

    await tester.tap(find.byKey(const Key('group-option-neriane')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const Key('group-option-mirela'))), before);
    expect(repository.groups, isEmpty);

    await tester.tap(find.text('Add 3'));
    await tester.pumpAndSettle();
    expect(repository.groups, [
      ['tor', 'mirela', 'neriane'],
    ]);
    expect(find.byKey(const Key('combatant-row-neriane')), findsOneWidget);
  });
}
