import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/repository/entity_api.dart';

import 'combat_fixtures.dart';
import 'entity_fixtures.dart';
import 'helpers/character_fakes.dart';

Map<String, dynamic> pilotJson() {
  final vehicle = vehicleJson(pilots: [ilsaPilot]);
  return {
    ...makeCharacterJson(
      name: 'Ilsa',
      status: 'Active',
      combat: {
        ...makeCombatJson(
          attacks: [
            {
              'itemId': 'w1',
              'name': 'Mazo de ejemplo',
              'attackBonus': 6,
              'damage': '2d6+3',
              'damageType': 'Bludgeoning',
              'properties': ['two-handed'],
              'notes': 'reload: action',
              'source': 'entity',
              'attackBreakdown': {
                'total': 6,
                'parts': [
                  {'source': 'proficiency', 'label': 'Proficiency', 'value': 3},
                  {'source': 'ability', 'label': 'Strength', 'value': 3},
                ],
              },
            },
          ],
        ),
        'entity': {
          'entityId': 'e1',
          'name': 'Coloso de ejemplo',
          'kind': 'vehicle',
          'attacksPerAction': 2,
          'attacksLabel': '2 attacks per action',
          'attackAbility': 'str',
          'attackAbilityChoices': ['str', 'dex', 'int'],
          'convertedActions': [
            {'key': 'dash', 'label': 'Dash'},
          ],
          'notes': ['Acts on the pilot\'s turn.'],
        },
      },
    ),
    'entities': [vehicle],
    'occupancy': {
      'entityId': 'e1',
      'ownerCharacterId': 'ch1',
      'seatKey': 'mando',
      'role': 'pilot',
      'coverFromOutside': true,
      'entity': vehicle,
      'attackAbility': 'str',
    },
  };
}

void main() {
  testWidgets('the pilot sees the vehicle HP next to its own and the vehicle attacks', (
    tester,
  ) async {
    final entities = FakeEntityRepository();
    await pumpCombat(
      tester,
      characters: FakeCharactersRepository(characters: [pilotJson()]),
      overrides: [entityRepositoryProvider.overrideWithValue(entities)],
    );

    expect(find.byKey(const Key('entity-header-hp')), findsOneWidget);
    expect(find.byKey(const Key('entity-header-hp-value')), findsOneWidget);
    expect(find.text('HP 30 / 40'), findsOneWidget);
    expect(find.text('2 attacks per action'), findsOneWidget);
    expect(find.text('Dash'), findsOneWidget);
    expect(find.text('Mazo de ejemplo'), findsOneWidget);
    expect(find.text('reload: action'), findsOneWidget);

    await tester.tap(find.byKey(const Key('entity-combat-ability')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dexterity').last);
    await tester.pumpAndSettle();
    expect(entities.calls.last.memberName, #attackAbility);
    expect(entities.calls.last.positionalArguments, ['ch1', 'dex']);
  });
}
