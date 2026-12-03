import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  test('timing and allows come from the resource json', () {
    final resource = CharacterResource.fromJson({
      'id': 'r1',
      'name': 'Relevo de ejemplo',
      'max': 1,
      'recharge': 'TurnStart',
      'timing': 'OutOfTurn',
      'allows': ['OwnAction', 'AllyAction', 'Other'],
    });
    expect(resource.timing, ResourceTiming.outOfTurn);
    expect(resource.allows, [ResourceAllowance.ownAction, ResourceAllowance.allyAction]);
    expect(CharacterResource.fromJson({'id': 'r2', 'name': 'X'}).timing, ResourceTiming.any);
  });

  testWidgets('out of turn and reaction resources go to the between turns group', (tester) async {
    final repo = repoCombat(
      combat: makeCombatJson(
        resources: [
          {'id': 'r1', 'name': 'Brío de ejemplo', 'max': 2, 'used': 0, 'recharge': 'ShortRest'},
          {
            'id': 'r2',
            'name': 'Relevo de ejemplo',
            'max': 1,
            'used': 0,
            'recharge': 'RoundStart',
            'timing': 'OutOfTurn',
            'allows': ['OwnAction', 'AllyAction'],
          },
          {
            'id': 'r3',
            'name': 'Quite de ejemplo',
            'max': 1,
            'used': 0,
            'recharge': 'TurnStart',
            'timing': 'Reaction',
          },
        ],
      ),
    );
    await pumpCombat(tester, characters: repo);
    await openCombatSection(tester, 'resources');

    Finder inGroup(String group, String row) =>
        find.descendant(of: find.byKey(Key(group)), matching: find.byKey(Key(row)));
    expect(find.text('BETWEEN TURNS'), findsOneWidget);
    expect(inGroup('combat-between-turns', 'resource-r2'), findsOneWidget);
    expect(inGroup('combat-between-turns', 'resource-r3'), findsOneWidget);
    expect(inGroup('combat-between-turns', 'resource-r1'), findsNothing);
    expect(inGroup('combat-resources', 'resource-r1'), findsOneWidget);
    expect(inGroup('combat-resources', 'resource-r2'), findsNothing);
    expect(
      find.text("Spent at the end of another creature's turn · Own action · Ally's action"),
      findsOneWidget,
    );
    expect(find.text('Reaction'), findsOneWidget);
    expect(find.byKey(const Key('resource-r1-timing')), findsNothing);
  });

  testWidgets('without between turns resources the group is not shown', (tester) async {
    final repo = repoCombat(
      combat: makeCombatJson(
        resources: [
          {'id': 'r1', 'name': 'Brío de ejemplo', 'max': 2, 'used': 0, 'recharge': 'ShortRest'},
        ],
      ),
    );
    await pumpCombat(tester, characters: repo);
    await openCombatSection(tester, 'resources');
    expect(find.text('BETWEEN TURNS'), findsNothing);
    expect(find.byKey(const Key('resource-r1')), findsOneWidget);
  });
}
