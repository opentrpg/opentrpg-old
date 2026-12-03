import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  group('spells in combat', () {
    group('detail, action type and breakdown', () {
      testWidgets('a prepared spell without numbers is shown with its action and its text', (
        tester,
      ) async {
        await pumpCombat(tester, characters: wizardCombat(), catalog: wizardCatalogCombat());
        final card = find.byKey(const Key('combat-spell-mage-armor'));
        expect(card, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.byKey(const Key('action-kind-action'))),
          findsOneWidget,
        );
        expect(find.descendant(of: card, matching: find.text('Acción')), findsOneWidget);
        expect(
          find.descendant(
            of: card,
            matching: find.text('You touch a willing creature who is not wearing armor.'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('The spellDetailCombat ends if'), findsNothing);
        expect(find.byKey(const Key('spell-facts-mage-armor')), findsNothing);
        expect(find.byKey(const Key('spell-damage-mage-armor')), findsNothing);
        final cast = find.byKey(const Key('spell-spend-mage-armor'));
        expect(find.descendant(of: cast, matching: find.text('Lanzar')), findsOneWidget);
        expect(find.byKey(const Key('spell-spend-fire-bolt')), findsNothing);
        expect(find.byKey(const Key('spell-concentrate-fire-bolt')), findsNothing);
      });

      testWidgets('casting a concentration spell spends the slot and concentrates', (tester) async {
        final repo = wizardCombat();
        await pumpCombat(tester, characters: repo, catalog: wizardCatalogCombat());
        await tapCombat(tester, 'spell-spend-bless');
        expect(repo.slotSpends, [(level: 1, amount: 1)]);
        expect(repo.concentrationCalls, ['bless']);
        expect((await repo.get('ch1')).concentratingOnSpellIndex, 'bless');
        expect(find.textContaining('Concentrándote en Bless'), findsOneWidget);
      });

      testWidgets('a concentration cantrip only concentrates', (tester) async {
        final repo = wizardCombat();
        await pumpCombat(tester, characters: repo, catalog: wizardCatalogCombat());
        expect(find.byKey(const Key('spell-spend-true-strike')), findsNothing);
        await tapCombat(tester, 'spell-concentrate-true-strike');
        expect(repo.slotSpends, isEmpty);
        expect(repo.concentrationCalls, ['true-strike']);
      });

      testWidgets('the detail button opens the spell sheet', (tester) async {
        await pumpCombat(tester, characters: wizardCombat(), catalog: wizardCatalogCombat());
        await tapCombat(tester, 'detail-spell-mage-armor');
        expect(find.byType(SpellDetailPage), findsOneWidget);
        expect(find.text('The spellDetailCombat ends if the target dons armor.'), findsOneWidget);
      });

      testWidgets('the damage breakdown explains the table and the critical hit', (tester) async {
        await pumpCombat(tester, characters: wizardCombat(), catalog: wizardCatalogCombat());
        await tapCombat(tester, 'spell-crit-fireball');
        await tapCombat(tester, 'stat-spell.fireball.damage');
        expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('breakdown-line-0'))).data,
          'Tabla del conjuro a nivel 3: 8d6',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('breakdown-line-1'))).data,
          'Crítico: dados doblados (16d6)',
        );
        expect(find.text('Sin modificador de característica'), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '16d6 fuego');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await tapCombat(tester, 'stat-spell.fire-bolt.damage');
        expect(
          tester.widget<Text>(find.byKey(const Key('breakdown-line-0'))).data,
          'Tabla del conjuro a nivel de personaje 5: 2d10',
        );
      });

      testWidgets('healing breaks down the ability modifier', (tester) async {
        await pumpCombat(tester, characters: casterCombat(), catalog: spellCatalogCombat());
        await tapCombat(tester, 'stat-spell.cure-wounds.heal');
        expect(
          tester.widget<Text>(find.byKey(const Key('breakdown-line-0'))).data,
          'Tabla del conjuro a nivel 1: 1d8 + MOD',
        );
        expect(find.text('Modificador de Sabiduría'), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '1d8+1');
      });

      testWidgets('the attack shows that it is an action', (tester) async {
        await pumpCombat(tester, characters: repoCombat());
        expect(
          find.descendant(
            of: find.byKey(const Key('attack-0')),
            matching: find.byKey(const Key('action-kind-action')),
          ),
          findsOneWidget,
        );
      });
    });
  });
}
