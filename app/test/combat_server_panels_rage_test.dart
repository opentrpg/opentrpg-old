import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_rows.dart';
import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/character_fakes.dart';

RunPanelsRepository _barbarian({required bool raging}) => RunPanelsRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: 'u1',
      classes: barbarianRogueClasses,
      combat: {
        ...combatWithPanels([barbarianJson(active: raging)]),
        'attacks': [
          {
            'name': 'Unarmed Strike',
            'attackBonus': 5,
            'damage': raging ? '1+6' : '1+3',
            'damageType': 'Bludgeoning',
            'properties': <String>[],
            'damageBreakdown': makeBreakdownJson([
              ('ability', 'Strength', 3),
              if (raging) ('state', 'Rage', 3),
            ]),
          },
        ],
      },
    ),
  ],
);

void main() {
  group('rage from the server panel', () {
    testWidgets('the attack takes the rage damage and its breakdown line from the server', (
      tester,
    ) async {
      await pumpCombat(tester, characters: _barbarian(raging: true));
      expect(find.byKey(const Key('attack-rage-0')), findsNothing);
      expect(find.textContaining('1 + 6'), findsWidgets);
      await tapCombat(tester, 'stat-attack.0.damage');
      final sheet = find.byKey(const Key('breakdown-sheet'));
      expect(find.descendant(of: sheet, matching: find.text('Rage')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '+6');
    });

    testWidgets('the active state row lists its modifiers', (tester) async {
      await pumpCombat(tester, characters: _barbarian(raging: true));
      expect(tester.widget<Text>(find.byKey(const Key('rage-modifier-0'))).data, '+3 damage');
    });

    testWidgets('without the raging state there is no modifier and no rage damage', (tester) async {
      await pumpCombat(tester, characters: _barbarian(raging: false));
      expect(find.byKey(const Key('rage-modifier-0')), findsNothing);
      expect(find.byKey(const Key('attack-rage-0')), findsNothing);
      expect(find.textContaining('1 + 3'), findsWidgets);
    });

    testWidgets('the rage row shows the remaining uses of its cost', (tester) async {
      await pumpCombat(tester, characters: _barbarian(raging: false));
      expect(tester.widget<Text>(find.byKey(const Key('rage-uses'))).data, '3 / 4 uses');
    });
  });
}
