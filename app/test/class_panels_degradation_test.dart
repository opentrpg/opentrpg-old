import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panels_fixtures.dart';

void main() {
  group('degradation', () {
    testWidgets('a warlock without pact slots does not fail nor show the Spells tab', (
      tester,
    ) async {
      await pumpClassPanels(tester, characters: repoClassPanels('warlock', 1));
      expect(find.byKey(const Key('combat-tab-spells')), findsNothing);
      expect(find.byKey(const Key('combat-pact-slots')), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('a bard without server data shows no panel', (tester) async {
      await pumpClassPanels(tester, characters: repoClassPanels('bard', 3));
      expect(find.byKey(const Key('class-panel-bard')), findsNothing);
    });
    testWidgets('a barbarian without server data shows no panel', (tester) async {
      await pumpClassPanels(tester, characters: repoClassPanels('barbarian', 3));
      expect(find.byKey(const Key('class-panel-barbarian')), findsNothing);
    });
  });
}
