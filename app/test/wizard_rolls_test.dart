import 'package:flutter/material.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('ability rolls', () {
    Future<void> toAbilities(WidgetTester tester) async {
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));
      await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-wizard')));
      await wizardNext(tester);
      await wizardTap(tester, find.text('Tirada'));
    }

    Future<void> typeRolls(WidgetTester tester, List<String> values) async {
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(find.byKey(Key('roll-score-$i')), values[i]);
      }
      await tester.pumpAndSettle();
    }

    Future<void> assign(WidgetTester tester, String ability, int slot) async {
      await wizardTap(tester, find.byKey(Key('wizard-roll-$ability')));
      await wizardTap(tester, find.byKey(Key('wizard-roll-$ability-slot-$slot')).last);
    }

    testWidgets('the virtual dice fill one roll or all six (4d6kh3)', (tester) async {
      await pumpWizard(tester, face: 5);
      await toAbilities(tester);
      await wizardTap(tester, find.byKey(const Key('roll-score-dice-0')));
      expect(
        tester.widget<TextField>(find.byKey(const Key('roll-score-0'))).controller!.text,
        '15',
      );
      expect(find.byKey(const Key('roll-sorted')), findsNothing);

      await wizardTap(tester, find.byKey(const Key('roll-all-scores')));
      for (var i = 0; i < 6; i++) {
        expect(tester.widget<TextField>(find.byKey(Key('roll-score-$i'))).controller!.text, '15');
      }
      expect(
        find.text('Sorted values: 15, 15, 15, 15, 15, 15. Assign each one only once.'),
        findsOneWidget,
      );
    });

    testWidgets('validates the range, sorts and demands assigning the six values', (tester) async {
      await pumpWizard(tester);
      await toAbilities(tester);
      expect(
        find.text(
          'Roll 4d6 six times, drop the lowest die of each roll and write the totals, '
          'or use the virtual dice.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('roll-score-5')), findsOneWidget);

      await typeRolls(tester, ['19', '2', '8', '14', '10', '13']);
      expect(find.text('3 to 18'), findsNWidgets(2));
      expect(find.byKey(const Key('roll-sorted')), findsNothing);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);
      expect(find.text('Escribe las seis tiradas (3 a 18)'), findsOneWidget);

      await typeRolls(tester, ['12', '15', '8', '14', '10', '13']);
      expect(find.text('3 to 18'), findsNothing);
      expect(
        find.text('Sorted values: 15, 14, 13, 12, 10, 8. Assign each one only once.'),
        findsOneWidget,
      );

      await wizardNext(tester);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);
      expect(find.text('Asigna las seis puntuaciones'), findsOneWidget);

      await assign(tester, 'int', 0);
      expect(wizardText(tester, 'wizard-final-int'), '16 (+3) · race +1');
      await wizardTap(tester, find.byKey(const Key('wizard-roll-dex')));
      expect(find.byKey(const Key('wizard-roll-dex-slot-0')), findsNothing);
      for (var slot = 1; slot < 6; slot++) {
        expect(find.byKey(Key('wizard-roll-dex-slot-$slot')), findsWidgets);
      }
      await wizardTap(tester, find.byKey(const Key('wizard-roll-dex-slot-1')).last);
      expect(wizardText(tester, 'wizard-final-dex'), '16 (+3) · race +2');
      await assign(tester, 'con', 2);
      await assign(tester, 'wis', 3);
      await assign(tester, 'cha', 4);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);
      await assign(tester, 'str', 5);

      final state = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('step-abilities'))),
      ).read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {'int': 15, 'dex': 14, 'con': 13, 'wis': 12, 'cha': 10, 'str': 8});

      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
    });

    test('repeated values are assigned separately and changing a roll resets', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(characterWizardControllerProvider(wizardArgs).notifier);
      controller.setMethod(AbilityMethod.rolled);
      for (final (i, v) in ['14', '14', '9', '9', '3', '18'].indexed) {
        controller.setRollInput(i, v);
      }
      var state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.rollValues, [18, 14, 14, 9, 9, 3]);
      controller.assignRoll('str', 1);
      controller.assignRoll('dex', 2);
      controller.assignRoll('con', 1);
      state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {'dex': 14, 'con': 14});
      controller.setRollInput(0, '15');
      state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.rollAssignment, isEmpty);
      expect(parseRollScore('2'), isNull);
      expect(parseRollScore('abc'), isNull);
      expect(parseRollScore('18'), 18);
    });
  });
}
