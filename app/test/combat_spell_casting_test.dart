import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/character_format.dart' show conditionTitle;
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  group('spells in combat', () {
    testWidgets('healing adds the modifier of the ability of its class', (tester) async {
      await pumpCombat(tester, characters: casterCombat(), catalog: spellCatalogCombat(), face: 6);
      await tapCombat(tester, 'spell-heal-cure-wounds');
      expect(find.text('Healing: Cure Wounds (level 1)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '7');
      expect(find.byKey(const Key('spell-crit-cure-wounds')), findsNothing);
    });

    FakeCharactersRepository slotless() {
      final json = makeCharacterJson(
        status: 'Active',
        hitPointsCurrent: 20,
        classes: [
          {'classIndex': 'ejemplo-penitente', 'className': 'Penitente de ejemplo', 'level': 3},
          {'classIndex': 'ejemplo-escriba', 'className': 'Escriba de ejemplo', 'level': 1},
        ],
        spells: [
          {'spellIndex': 'burning-hands', 'classIndex': 'ejemplo-penitente'},
          {'spellIndex': 'shield', 'classIndex': 'ejemplo-escriba'},
        ],
        combat: makeCombatJson(spellSlots: const []),
      );
      (json['sheet'] as Map<String, dynamic>)['spellcasting'] = [
        {
          'classIndex': 'ejemplo-penitente',
          'ability': 'wis',
          'saveDc': 13,
          'attackBonus': 5,
          'maxSpellLevel': 2,
          'progression': 'hitPoints',
          'hitPointCost': [2, 4, 6],
          'usesResource': 'ejemplo-plegarias',
        },
        {
          'classIndex': 'ejemplo-escriba',
          'ability': 'int',
          'saveDc': 11,
          'attackBonus': 3,
          'maxSpellLevel': 1,
          'progression': 'ritualsOnly',
        },
      ];
      return FakeCharactersRepository(characters: [json]);
    }

    testWidgets('a class without slots casts paying HP at the chosen level', (tester) async {
      final repo = slotless();
      await pumpCombat(tester, characters: repo, catalog: spellCatalogCombat());

      await tapCombat(tester, 'spell-level-burning-hands');
      expect(find.text('3'), findsNothing);
      await tapCombat(tester, find.text('2').last);
      expect(
        tester.widget<Text>(find.byKey(const Key('spell-hp-cost-burning-hands'))).data,
        'No slots: casting it at level 2 costs 4 HP.',
      );

      await tapCombat(tester, 'spell-spend-burning-hands');
      expect(repo.hitPointCasts, [(classIndex: 'ejemplo-penitente', spellLevel: 2)]);
      expect(repo.slotSpends, isEmpty);
      expect(find.text('Burning Hands cast at level 2: you lose 4 HP.'), findsOneWidget);
    });

    testWidgets('a class that only casts rituals spends nothing', (tester) async {
      final repo = slotless();
      await pumpCombat(tester, characters: repo, catalog: spellCatalogCombat());

      final cast = find.byKey(const Key('spell-spend-shield'));
      expect(find.descendant(of: cast, matching: find.text('Cast as ritual')), findsOneWidget);
      await tapCombat(tester, cast);
      expect(repo.slotSpends, isEmpty);
      expect(repo.hitPointCasts, isEmpty);
      expect(find.text('Shield cast as a ritual (10 minutes more).'), findsOneWidget);
    });

    testWidgets('the rituals of a class without spells are only cast as a ritual', (tester) async {
      final speak = spellDetailCombat({
        'index': 'speak-with-animals',
        'name': 'Speak with Animals',
        'level': 1,
        'castingTime': '1 action',
        'ritual': true,
      });
      final json = makeCharacterJson(
        status: 'Active',
        classes: [
          {'classIndex': 'barbarian', 'className': 'Barbarian', 'level': 3},
        ],
        spells: [
          {'spellIndex': 'speak-with-animals', 'classIndex': 'barbarian', 'alwaysPrepared': true},
        ],
        combat: makeCombatJson(spellSlots: const []),
      );
      final repo = FakeCharactersRepository(characters: [json]);
      await pumpCombat(
        tester,
        characters: repo,
        catalog: FakeCatalogRepository(spellDetails: {speak.index: speak}),
      );

      expect(
        tester.widget<Text>(find.byKey(const Key('spell-cost-speak-with-animals'))).data,
        'Ritual',
      );
      final cast = find.byKey(const Key('spell-spend-speak-with-animals'));
      expect(find.descendant(of: cast, matching: find.text('Cast as ritual')), findsOneWidget);
      await tapCombat(tester, cast);
      expect(repo.spellCasts.single.ritual, isTrue);
      expect(repo.slotSpends, isEmpty);
      expect(find.text('Speak with Animals cast as a ritual (10 minutes more).'), findsOneWidget);

      final detail = await repo.get('ch1');
      expect(
        [for (final c in detail.conditions) (c.index, c.note)],
        [('ritual-speak-with-animals', 'Speak with Animals')],
      );
      expect(find.textContaining('Ritual active: Speak with Animals'), findsWidgets);
      expect(
        conditionTitle(lookupDnd5eLocalizations(const Locale('en')), 'ritual-speak-with-animals'),
        'Ritual active: Speak with animals',
      );
    });
  });
}
