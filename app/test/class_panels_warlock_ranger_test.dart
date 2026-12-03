import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show rangerJson, warlockJson;
import 'class_panels_fixtures.dart';
import 'class_panels_six_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/combat_tabs.dart';

void main() {
  testWidgets('warlock: pact slots are spent and the lists come from the server panel', (
    tester,
  ) async {
    final repo = panelsRepo(warlockClasses, [warlockJson()], spellSlots: const []);
    await pumpClassPanels(tester, characters: repo);
    expect(find.byKey(const Key('class-panel-warlock')), findsOneWidget);
    expect(find.text('Agonizing Blast'), findsOneWidget);
    expect(find.text('Known: 4'), findsOneWidget);
    expect(find.byKey(const Key('mystic-arcanum-value-spell-level')), findsOneWidget);
    await openCombatSection(tester, 'actions');
    expect(find.byKey(const Key('combat-tab-spells')), findsNothing);
  });

  testWidgets('ranger: the options and the counts come from the server panel', (tester) async {
    final repo = panelsRepo(rangerClasses, [rangerJson()]);
    await pumpClassPanels(tester, characters: repo);
    expect(find.text('Count: 2'), findsOneWidget);
    expect(find.text('Undead'), findsOneWidget);
    expect(find.byKey(const Key('extra-attack-text')), findsOneWidget);
  });
}
