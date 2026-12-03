import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'sheet_rules_fixtures.dart';

void main() {
  group('Spells', () {
    testWidgets('granted spells go in their own section and a changed ability is marked', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            classes: [
              {'classIndex': 'wizard', 'className': 'Wizard', 'level': 3},
            ],
            spellcasting: [
              {
                'classIndex': 'wizard',
                'ability': 'wis',
                'saveDc': 13,
                'attackBonus': 5,
                'abilityOverridden': true,
              },
              {
                'classIndex': 'brio-ejemplo-chispa',
                'name': 'Chispa de ejemplo',
                'ability': 'int',
                'saveDc': 13,
                'attackBonus': 5,
              },
            ],
            overrides: [
              {'field': 'spellcastingAbility.wizard', 'value': 5, 'note': 'Regla de mesa'},
            ],
            spells: [
              {
                'spellIndex': 'magic-missile',
                'classIndex': 'brio-ejemplo-chispa',
                'spellName': 'Magic Missile',
                'spellLevel': 1,
                'alwaysPrepared': true,
              },
              {
                'spellIndex': 'fire-bolt',
                'classIndex': 'wizard',
                'spellName': 'Fire Bolt',
                'spellLevel': 0,
              },
            ],
            resources: [
              {
                'id': 'r1',
                'key': 'brio-ejemplo-chispa.magic-missile',
                'name': 'Magic Missile',
                'max': 1,
                'used': 0,
                'recharge': 'LongRest',
              },
            ],
          ),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: repository,
        ),
      );
      await openDetailTab(tester, 'tab-spells');

      final section = find.byKey(const Key('spells-granted-brio-ejemplo-chispa'));
      expect(section, findsOneWidget);
      expect(
        find.descendant(of: section, matching: find.text('Chispa de ejemplo: ')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('spell-brio-ejemplo-chispa-magic-missile')), findsOneWidget);
      expect(find.textContaining('1 of 1 use per long rest'), findsOneWidget);
      expect(find.byKey(const Key('spell-magic-missile')), findsNothing);
      expect(find.byKey(const Key('spell-fire-bolt')), findsOneWidget);

      expect(find.byKey(const Key('sheet-spell-ability-wizard')), findsOneWidget);
      expect(find.text(' · Wisdom'), findsOneWidget);
      expect(find.byKey(const Key('override-spellcastingAbility.wizard')), findsOneWidget);
    });

    testWidgets('own cantrip DC and attack and the spell critical range', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            classes: [
              {'classIndex': 'sorcerer', 'className': 'Sorcerer', 'level': 3},
            ],
            spellcasting: [
              {
                'classIndex': 'sorcerer',
                'ability': 'cha',
                'saveDc': 11,
                'attackBonus': 3,
                'cantripSaveDc': 13,
                'cantripAttackBonus': 5,
                'criticalRange': 19,
                'criticalRangeSource': 'Chispa (nivel 3)',
                'saveAutoFail': 2,
              },
            ],
            breakdowns: {
              'spellSaveDc.sorcerer.cantrip': makeBreakdownJson([
                ('base', 'Base', 8),
                ('proficiency', 'Competencia', 2),
                ('ability', 'Carisma', 1),
                ('feature', 'Chispa (nivel 3)', 2),
              ]),
            },
          ),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: repository,
        ),
      );
      await openDetailTab(tester, 'tab-spells');

      expect(tester.widget<Text>(find.byKey(const Key('sheet-cantrip-dc-sorcerer'))).data, '13');
      expect(
        tester.widget<Text>(find.byKey(const Key('sheet-cantrip-attack-sorcerer'))).data,
        '+5',
      );
      expect(find.byKey(const Key('sheet-spell-crit-sorcerer')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('sheet-spell-autofail-sorcerer'))).data,
        ' · Saves fail on 1-2',
      );

      await tapSheetRules(tester, find.byKey(const Key('sheet-cantrip-dc-sorcerer')));
      expect(find.text('Chispa (nivel 3)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '13');
    });
  });
}
