import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
import 'package:opentrpg_dnd5e/encounter/ui/hp_kind_button.dart';

import 'encounter_fixtures.dart';
import 'helpers/encounter_fakes.dart';

Combatant _pilot() {
  final base = makeCharacterCombatant(id: 'p1', name: 'Ilsa', initiative: 15);
  return Combatant(
    id: base.id,
    isCreature: false,
    name: base.name,
    characterId: base.characterId,
    initiative: base.initiative,
    attitude: base.attitude,
    armorClass: base.armorClass,
    hitPointsMax: base.hitPointsMax,
    hitPointsCurrent: base.hitPointsCurrent,
    character: base.character,
    entity: const CombatantEntity(
      id: 'e1',
      name: 'Coloso de ejemplo',
      armorClass: 15,
      hitPointsCurrent: 30,
      hitPointsMax: 40,
      cover: true,
    ),
  );
}

void main() {
  test('the combatant reads the entity it is inside and the change can target it', () {
    final combatant = Combatant.fromJson({
      'id': 'p1',
      'kind': 'Character',
      'name': 'Ilsa',
      'entity': {
        'id': 'e1',
        'name': 'Coloso de ejemplo',
        'armorClass': 15,
        'hitPointsCurrent': 30,
        'hitPointsMax': 40,
        'cover': true,
        'role': 'pilot',
        'kind': 'vehicle',
      },
    });
    expect(combatant.entity?.name, 'Coloso de ejemplo');
    expect(combatant.entity?.cover, isTrue);
    expect(const HitPointsChange(combatantId: 'p1', delta: -5, entityId: 'e1').toJson(), {
      'combatantId': 'p1',
      'hitPointsDelta': -5,
      'entityId': 'e1',
    });
  });

  testWidgets('the row shows the vehicle and the damage can go to it', (tester) async {
    final repository = await pumpEncounter(
      tester,
      encounter: FakeEncounterRepository(combatants: [_pilot()]),
    );

    expect(find.text('Coloso de ejemplo · AC 15 · 30/40 HP'), findsOneWidget);
    expect(find.byKey(const Key('combatant-cover-p1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('combatant-row-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hp-target-entity')));
    await tester.pumpAndSettle();
    expect(tester.widget<HpKindButton>(find.byKey(const Key('hp-temporary'))).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('hp-change-field')), '-8');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final change = repository.hitPointCalls.single.single;
    expect(change.delta, -8);
    expect(change.entityId, 'e1');

    await tester.tap(find.byKey(const Key('hp-undo')));
    await tester.pumpAndSettle();
    expect(repository.hitPointCalls.last.single.entityId, 'e1');
    expect(repository.hitPointCalls.last.single.setCurrent, 30);
  });
}
