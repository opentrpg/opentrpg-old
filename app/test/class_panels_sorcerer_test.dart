import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_dnd5e/catalog/ui/catalog_detail_links.dart' show DetailInfoButton;
import 'package:opentrpg_dnd5e/characters/ui/combat/panels/panel_support.dart' show FeatureReminder;

import 'helpers/combat_tabs.dart';
import 'class_panels_fixtures.dart';

void main() {
  testWidgets('a feature reminder without an index has no info button', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FeatureReminder(
                key: Key('without-index'),
                icon: AppIcons.bolt,
                title: 'Sin índice',
                text: 'Texto.',
              ),
              FeatureReminder(
                key: Key('with-index'),
                icon: AppIcons.bolt,
                title: 'Con índice',
                text: 'Texto.',
                featureIndex: 'uncanny-dodge',
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('without-index')),
        matching: find.byType(DetailInfoButton),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('with-index')),
        matching: find.byKey(const Key('feature-info-uncanny-dodge')),
      ),
      findsOneWidget,
    );
  });
  testWidgets('sorcerer: converts slot into points and points into slot', (tester) async {
    final repo = repoClassPanels(
      'sorcerer',
      3,
      resources: [resourceClassPanels('s1', 'sorcery-points', 'Sorcery Points', 3, used: 1)],
      spellSlots: [
        {'level': 1, 'max': 4, 'used': 0},
        {'level': 2, 'max': 2, 'used': 0},
      ],
    );
    await pumpClassPanels(tester, characters: repo);
    expect(textClassPanels(tester, 'sorcerer-points-uses'), '2 / 3');
    expect(
      tester.widget<ActionChip>(find.byKey(const Key('sorcerer-slot-to-points-2'))).onPressed,
      isNull,
    );

    await tapClassPanels(tester, 'sorcerer-slot-to-points-1');
    expect(repo.slotSpends, [(level: 1, amount: 1)]);
    expect(repo.resourceRestores, [(id: 's1', amount: 1)]);
    expect(textClassPanels(tester, 'sorcerer-points-uses'), '3 / 3');

    await tapClassPanels(tester, 'sorcerer-points-to-slot-1');
    expect(repo.resourceSpends, [(id: 's1', amount: 2)]);
    expect(repo.slotRestores, [(level: 1, amount: 1)]);

    await openCombatSection(tester, 'resources');
    await tapClassPanels(tester, 'resource-s1-pips');
    expect(repo.resourceSpends.last, (id: 's1', amount: 1));
  });
}
