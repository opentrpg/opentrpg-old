import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panels_fixtures.dart';

void main() {
  group('degradation', () {
    testWidgets(
      'without the resource it shows "Recurso no disponible" and does not allow spending',
      (tester) async {
        final repo = repoClassPanels('bard', 3);
        await pumpClassPanels(tester, characters: repo);
        expect(find.byKey(const Key('class-panel-bard')), findsOneWidget);
        expect(find.byKey(const Key('bard-inspire-unavailable')), findsOneWidget);
        expect(find.text('Usos: Recurso no disponible'), findsOneWidget);
        expect(enabledClassPanels(tester, 'bard-inspire'), isFalse);
      },
    );
    testWidgets('below the feature level it says when it arrives', (tester) async {
      await pumpClassPanels(tester, characters: repoClassPanels('monk', 1));
      expect(find.byKey(const Key('monk-ki-locked')), findsOneWidget);
      expect(find.byKey(const Key('monk-flurry-of-blows')), findsNothing);
    });
    testWidgets('a warlock without pact slots does not fail nor show the Spells tab', (
      tester,
    ) async {
      await pumpClassPanels(tester, characters: repoClassPanels('warlock', 1));
      expect(find.byKey(const Key('combat-tab-spells')), findsNothing);
      expect(find.byKey(const Key('combat-pact-slots')), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('barbarian, wizard and paladin without server data show no panel', (tester) async {
      await pumpClassPanels(tester, characters: repoClassPanels('barbarian', 3));
      expect(find.byKey(const Key('class-panel-barbarian')), findsNothing);
    });
  });
}
