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
    expect(find.text('Bardo (nivel 5)'), findsOneWidget);
    expect(textClassPanels(tester, 'bard-inspiration-die'), 'Dado: d8');
    expect(textClassPanels(tester, 'bard-inspire-uses'), '3 / 3');

    await tapClassPanels(tester, 'bard-inspire');
    expect(repo.resourceSpends, [(id: 'b1', amount: 1)]);
    expect(textClassPanels(tester, 'bard-inspire-uses'), '2 / 3');
    expect(find.text('Inspiración bárdica concedida: 1d8.'), findsOneWidget);
  });
  testWidgets('bard: the inspiration die arrives with the resource', (tester) async {
    final resource = {
      ...resourceClassPanels('b1', 'bardic-inspiration', 'Bardic Inspiration', 3),
      'dice': 'd10',
    };
    final repo = repoClassPanels('bard', 5, resources: [resource]);
    await pumpClassPanels(tester, characters: repo);
    expect(textClassPanels(tester, 'bard-inspiration-die'), 'Dado: d10');
    expect(find.text('Inspirar (1d10)'), findsOneWidget);
  });
  testWidgets('cleric: Channel Divinity and Destroy Undead by level', (tester) async {
    final repo = repoClassPanels(
      'cleric',
      8,
      resources: [resourceClassPanels('c1', 'channel-divinity', 'Channel Divinity', 2)],
    );
    await pumpClassPanels(tester, characters: repo);
    expect(find.byKey(const Key('class-panel-cleric')), findsOneWidget);
    expect(find.text('Destruir muertos vivientes: VD 1 o inferior'), findsOneWidget);

    await tapClassPanels(tester, 'cleric-channel-divinity');
    expect(repo.resourceSpends, [(id: 'c1', amount: 1)]);
    expect(textClassPanels(tester, 'cleric-channel-divinity-uses'), '1 / 2');
  });
  testWidgets('druid: maximum CR, spending Wild Shape turns on the local switch', (tester) async {
    final repo = repoClassPanels(
      'druid',
      4,
      resources: [resourceClassPanels('d1', 'wild-shape', 'Wild Shape', 2)],
    );
    await pumpClassPanels(tester, characters: repo);
    expect(find.text('VD máximo: 1/2'), findsOneWidget);
    SwitchListTile toggle() =>
        tester.widget<SwitchListTile>(find.byKey(const Key('druid-wild-shape-active')));
    expect(toggle().value, isFalse);

    await tapClassPanels(tester, 'druid-wild-shape');
    expect(repo.resourceSpends, [(id: 'd1', amount: 1)]);
    expect(toggle().value, isTrue);

    await tapClassPanels(tester, 'druid-wild-shape-active');
    expect(toggle().value, isFalse);
    expect(repo.resourceSpends, hasLength(1));
  });
}
