import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show wizardJson;
import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  Future<void> expectPanelFirst(WidgetTester tester) async {
    final panel = tester.getTopLeft(find.byKey(const Key('class-panel-wizard'))).dy;
    expect(panel, lessThan(tester.getTopLeft(find.byKey(const Key('combat-attacks'))).dy));
    expect(panel, lessThan(tester.getTopLeft(find.byKey(const Key('combat-spells'))).dy));
  }

  testWidgets('the class panel heads Actions, above attacks and spells, narrow and wide', (
    tester,
  ) async {
    final repo = casterCombat();
    (repo.characterJson('ch1')['combat'] as Map<String, dynamic>)['panels'] = [wizardJson()];
    await pumpCombat(tester, characters: repo, catalog: spellCatalogCombat());
    await expectPanelFirst(tester);

    tester.view.physicalSize = const Size(1400, 7000);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('combat-side')), findsOneWidget);
    await expectPanelFirst(tester);
  });
}
