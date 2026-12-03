import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panels_fixtures.dart';

void main() {
  testWidgets('bard: die by level and Inspire spends a use', (tester) async {
    final repo = repoClassPanels(
      'bard',
      5,
      resources: [resourceClassPanels('b1', 'bardic-inspiration', 'Bardic Inspiration', 3)],
    );
    await pumpClassPanels(tester, characters: repo);
    expect(find.byKey(const Key('class-panel-bard')), findsOneWidget);
    expect(find.text('bard (level 5)'), findsOneWidget);
    expect(textClassPanels(tester, 'bard-inspiration-die'), 'Die: d8');
    expect(textClassPanels(tester, 'bard-inspire-uses'), '3 / 3');

    await tapClassPanels(tester, 'bard-inspire');
    expect(repo.resourceSpends, [(id: 'b1', amount: 1)]);
    expect(textClassPanels(tester, 'bard-inspire-uses'), '2 / 3');
    expect(find.text('Bardic Inspiration granted: 1d8.'), findsOneWidget);
  });
  testWidgets('bard: the inspiration die arrives with the resource', (tester) async {
    final resource = {
      ...resourceClassPanels('b1', 'bardic-inspiration', 'Bardic Inspiration', 3),
      'dice': 'd10',
    };
    final repo = repoClassPanels('bard', 5, resources: [resource]);
    await pumpClassPanels(tester, characters: repo);
    expect(textClassPanels(tester, 'bard-inspiration-die'), 'Die: d10');
    expect(find.text('Inspire (1d10)'), findsOneWidget);
  });
}
