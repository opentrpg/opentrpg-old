import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('attacks and dice', () {
    test('CombatAttack.fromJson reads attackBreakdown and damageBreakdown', () {
      final attack = CombatAttack.fromJson({
        'name': 'Longsword',
        'attackBonus': 6,
        'damage': '1d8+4',
        'attackBreakdown': makeBreakdownJson([
          ('ability', 'Fuerza', 3),
          ('proficiency', 'Competencia', 2),
          ('item', 'Espada +1', 1),
        ]),
        'damageBreakdown': makeBreakdownJson([('ability', 'Fuerza', 3), ('item', 'Espada +1', 1)]),
      });
      expect(attack.attackBreakdown!.total, 6);
      expect(attack.attackBreakdown!.parts.last.source, 'item');
      expect(attack.damageBreakdown!.total, 4);
      expect(attack.damageBreakdown!.parts, hasLength(2));
      expect(CombatAttack.fromJson({'name': 'Dagger'}).attackBreakdown, isNull);
    });

    testWidgets('tapping the bonus or the damage of an attack opens its breakdown', (tester) async {
      await pumpCombat(
        tester,
        characters: repoCombat(
          combat: makeCombatJson(
            attacks: [
              {
                'name': 'Longsword',
                'attackBonus': 6,
                'damage': '1d8+4',
                'damageType': 'Slashing',
                'properties': <String>[],
                'attackBreakdown': makeBreakdownJson([
                  ('ability', 'Fuerza', 3),
                  ('proficiency', 'Competencia', 2),
                  ('item', 'Espada +1', 1),
                ]),
                'damageBreakdown': makeBreakdownJson([
                  ('ability', 'Fuerza', 3),
                  ('item', 'Espada +1', 1),
                ]),
              },
            ],
          ),
        ),
      );

      expect(find.byKey(const Key('stat-mark-attack.0.bonus')), findsOneWidget);
      expect(find.byKey(const Key('stat-mark-attack.0.damage')), findsOneWidget);

      await tapCombat(tester, 'stat-attack.0.bonus');
      expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
      final sheet = find.byKey(const Key('breakdown-sheet'));
      expect(find.descendant(of: sheet, matching: find.text('Competencia')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Espada +1')), findsOneWidget);
      expect(find.text('Ataque: Espada larga'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '+6');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapCombat(tester, 'stat-attack.0.damage');
      expect(find.text('Daño: Espada larga'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '+4');
    });

    testWidgets('shows the DTO attacks with their bonus', (tester) async {
      await pumpCombat(
        tester,
        characters: repoCombat(
          combat: makeCombatJson(
            attacks: [
              {
                'name': 'Longsword',
                'attackBonus': 5,
                'damage': '1d8+3',
                'damageType': 'Slashing',
                'versatileDamage': '1d10+3',
                'properties': ['Versatile'],
              },
              {
                'name': 'Unarmed Strike',
                'attackBonus': 3,
                'damage': '1+1',
                'damageType': 'Bludgeoning',
                'properties': <String>[],
              },
            ],
          ),
        ),
      );
      expect(find.text('Espada larga'), findsOneWidget);
      expect(find.textContaining('Longsword'), findsNothing);
      expect(find.text('+5'), findsOneWidget);
      expect(find.text('1d8 + 3 cortante'), findsOneWidget);
      expect(find.textContaining('Slashing'), findsNothing);
      expect(find.text('Versátil (1d10 + 3)'), findsOneWidget);
      expect(find.textContaining('Versatile'), findsNothing);
      expect(find.text('Unarmed Strike'), findsOneWidget);
      expect(find.text('+3'), findsOneWidget);
      expect(find.text('Tirar ataque'), findsNWidgets(2));
    });
  });
}
