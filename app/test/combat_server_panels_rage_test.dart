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
      combat: combatWithPanels([barbarianJson(active: raging)]),
    ),
  ],
);

void main() {
  group('rage from the server panel', () {
    testWidgets('while the server says raging, melee attacks add the rage damage', (tester) async {
      await pumpCombat(tester, characters: _barbarian(raging: true));
      expect(find.byKey(const Key('attack-rage-0')), findsOneWidget);
      expect(find.textContaining('+3'), findsWidgets);
    });

    testWidgets('without the raging state no rage damage is shown', (tester) async {
      await pumpCombat(tester, characters: _barbarian(raging: false));
      expect(find.byKey(const Key('attack-rage-0')), findsNothing);
    });
  });
}
