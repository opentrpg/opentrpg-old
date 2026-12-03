import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('class panels', () {
    testWidgets('the wizard sees their spellbook and uses Arcane Recovery', (tester) async {
      final repo = repoCombat(
        classes: const [
          {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
        ],
        combat: makeCombatJson(
          spellSlots: [
            {'level': 1, 'max': 4, 'used': 3},
            {'level': 2, 'max': 3, 'used': 1},
          ],
          classPanels: [
            {
              'classIndex': 'wizard',
              'level': 4,
              'data': {
                'spellbook': ['magic-missile', 'shield'],
                'prepared': ['magic-missile'],
                'preparedMax': 5,
                'arcaneRecovery': {'used': false, 'slotLevelsRecoverable': 2},
              },
            },
          ],
        ),
      );
      await pumpCombat(
        tester,
        characters: repo,
        catalog: FakeCatalogRepository(
          spellDetails: {
            'magic-missile': const SpellDetail(
              index: 'magic-missile',
              name: 'Magic Missile',
              level: 1,
            ),
          },
        ),
      );
      await openCombatSection(tester, 'spells');
      expect(find.text('Prepared: 1 / 5'), findsOneWidget);
      await tapCombat(tester, find.byKey(const Key('wizard-spellbook')));
      expect(find.text('Magic Missile'), findsOneWidget);
      expect(find.text('Shield'), findsOneWidget);

      await openCombatSection(tester, 'more');
      await tapCombat(tester, 'arcane-recovery');
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byKey(const Key('arcane-confirm'))).onPressed,
        isNull,
      );
      await tapCombat(tester, 'arcane-level-2-plus');
      expect(find.text('Levels selected: 2 / 2'), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byKey(const Key('arcane-level-1-plus'))).onPressed,
        isNull,
      );
      await tapCombat(tester, 'arcane-confirm');
      expect(repo.classActions.single.action, 'arcane-recovery');
      expect(repo.classActions.single.body, {
        'slotLevels': [2],
      });
    });

    testWidgets('a used Arcane Recovery stays disabled', (tester) async {
      await pumpCombat(
        tester,
        characters: repoCombat(
          classes: const [
            {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
          ],
          combat: makeCombatJson(
            classPanels: [
              {
                'classIndex': 'wizard',
                'level': 4,
                'data': {
                  'spellbook': <String>[],
                  'arcaneRecovery': {'used': true, 'slotLevelsRecoverable': 2},
                },
              },
            ],
          ),
        ),
      );
      await openCombatSection(tester, 'more');
      expect(find.text('Arcane Recovery (used)'), findsOneWidget);
      expect(
        tester.widget<ButtonStyleButton>(find.byKey(const Key('arcane-recovery'))).onPressed,
        isNull,
      );
    });
  });
}
