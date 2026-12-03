import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('ability rolls', () {
    Future<void> toAbilities(WidgetTester tester, {String method = 'Invented roll'}) async {
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));
      await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-wizard')));
      await wizardNext(tester);
      await wizardTap(tester, find.text(method));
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

    String field(WidgetTester tester, int i) =>
        tester.widget<TextField>(find.byKey(Key('roll-score-$i'))).controller!.text;

    testWidgets('the virtual dice use the method dice (3d4)', (tester) async {
      await pumpWizard(tester, face: 3, methods: const [inventedArray, inventedRoll]);
      await toAbilities(tester);
      await wizardTap(tester, find.byKey(const Key('roll-score-dice-0')));
      expect(field(tester, 0), '9');
      expect(find.byKey(const Key('roll-sorted')), findsNothing);

      await wizardTap(tester, find.byKey(const Key('roll-all-scores')));
      for (var i = 0; i < 6; i++) {
        expect(field(tester, i), '9');
      }
      expect(
        find.text('Sorted values: 9, 9, 9, 9, 9, 9. Assign each one only once.'),
        findsOneWidget,
      );
    });

    testWidgets('a roll that drops dice keeps the highest (4d4, drop 1)', (tester) async {
      await pumpWizard(tester, face: 3, methods: const [inventedRoll, inventedRollDrop]);
      await toAbilities(tester, method: 'Invented roll with drop');
      expect(
        find.text(
          'Roll 4d4 six times, drop the lowest die of each roll and write the totals, '
          'or use the virtual dice.',
        ),
        findsOneWidget,
      );
      await wizardTap(tester, find.byKey(const Key('roll-score-dice-0')));
      expect(field(tester, 0), '9');
    });

    testWidgets('validates the range, sorts and demands assigning the six values', (tester) async {
      final setup = await pumpWizard(tester, methods: const [inventedArray, inventedRoll]);
      await toAbilities(tester);
      expect(
        find.text('Roll 3d4 six times and write the totals, or use the virtual dice.'),
        findsOneWidget,
      );

      await typeRolls(tester, ['13', '2', '8', '11', '10', '12']);
      expect(find.text('3 to 12'), findsNWidgets(2));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);
      expect(find.text('Enter the six rolls (3 to 12)'), findsOneWidget);

      await typeRolls(tester, ['7', '12', '3', '11', '5', '9']);
      expect(find.text('3 to 12'), findsNothing);
      expect(
        find.text('Sorted values: 12, 11, 9, 7, 5, 3. Assign each one only once.'),
        findsOneWidget,
      );
      await wizardNext(tester);
      expect(find.text('Assign the six scores'), findsOneWidget);

      await assign(tester, 'int', 0);
      expect(wizardText(tester, 'wizard-final-int'), '13 (+1) · race +1');
      await wizardTap(tester, find.byKey(const Key('wizard-roll-dex')));
      expect(find.byKey(const Key('wizard-roll-dex-slot-0')), findsNothing);
      await wizardTap(tester, find.byKey(const Key('wizard-roll-dex-slot-1')).last);
      await assign(tester, 'con', 2);
      await assign(tester, 'wis', 3);
      await assign(tester, 'cha', 4);
      await assign(tester, 'str', 5);

      final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {'int': 12, 'dex': 11, 'con': 9, 'wis': 7, 'cha': 5, 'str': 3});
      expect(state.toPatch().toJson()['abilityScoreMethod'], 'test-roll');
      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
    });

    testWidgets('array: assigns the declared values', (tester) async {
      final setup = await pumpWizard(tester, methods: const [inventedArray, inventedRoll]);
      await toAbilities(tester, method: 'Invented list');
      expect(find.text('Assign 9, 9, 8, 8, 7, 7, using each value only once.'), findsOneWidget);
      for (final (slot, key) in ['str', 'dex', 'con', 'int', 'wis', 'cha'].indexed) {
        await wizardTap(tester, find.byKey(Key('wizard-array-$key')));
        await wizardTap(tester, find.byKey(Key('wizard-array-$key-slot-$slot')).last);
      }
      final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {'str': 9, 'dex': 9, 'con': 8, 'int': 8, 'wis': 7, 'cha': 7});
      expect(state.toPatch().toJson()['abilityScoreMethod'], 'test-list');
      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
    });

    test('repeated values are assigned separately and changing a roll resets', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(characterWizardControllerProvider(wizardArgs).notifier);
      controller.setAbilityMethods(const [inventedRoll]);
      for (final (i, v) in ['11', '11', '4', '4', '3', '12'].indexed) {
        controller.setRollInput(i, v);
      }
      var state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.rollValues, [12, 11, 11, 4, 4, 3]);
      controller.assignRoll('str', 1);
      controller.assignRoll('dex', 2);
      controller.assignRoll('con', 1);
      state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {'dex': 11, 'con': 11});
      controller.setRollInput(0, '10');
      state = container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.rollAssignment, isEmpty);
      expect(inventedRoll.parseRoll('2'), isNull);
      expect(inventedRoll.parseRoll('abc'), isNull);
      expect(inventedRoll.parseRoll('12'), 12);
    });
  });
}
