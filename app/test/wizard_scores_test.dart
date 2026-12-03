import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

Future<void> _toAbilities(WidgetTester tester) async {
  await wizardName(tester);
  await wizardNext(tester);
  await wizardTap(tester, find.byKey(const Key('race-human')));
  await wizardNext(tester);
  await wizardTap(tester, find.byKey(const Key('class-fighter')));
  await wizardNext(tester);
}

void main() {
  group('scores', () {
    test('point buy follows the invented budget and costs', () {
      const exact = {'str': 11, 'dex': 11, 'con': 7, 'int': 7, 'wis': 6, 'cha': 6};
      const over = {'str': 11, 'dex': 11, 'con': 8, 'int': 7, 'wis': 6, 'cha': 6};
      final abilities = const WizardState().steps.indexOf(WizardStep.abilities);
      WizardState of(Map<String, int> scores) => WizardState(
        abilityMethods: const [inventedPointBuy],
        methodIndex: inventedPointBuy.index,
        pointBuyScores: scores,
      );

      expect(of(exact).pointBuySpent, 12);
      expect(of(exact).validate(abilities), isNull);
      expect(of(over).pointBuySpent, 13);
      expect(of(over).validate(abilities), 'You went over 12 points');
    });

    testWidgets('no declared method: typed scores only, sent without a method', (tester) async {
      final setup = await pumpWizard(tester);
      await _toAbilities(tester);

      expect(find.byKey(const Key('wizard-method')), findsNothing);
      expect(find.byKey(const Key('wizard-method-name')), findsNothing);
      expect(find.byKey(const Key('wizard-pb-remaining')), findsNothing);
      expect(find.byKey(const Key('roll-help')), findsNothing);
      expect(find.text('Type each score, from 1 to 30.'), findsOneWidget);
      await wizardNext(tester);
      expect(find.text('Scores go from 1 to 30'), findsOneWidget);

      await typeWizardScores(tester, {...typedEights, 'str': 30, 'dex': 1});
      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
      final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.abilities, {...typedEights, 'str': 30, 'dex': 1});
      expect(state.toPatch().toJson().containsKey('abilityScoreMethod'), isFalse);
    });

    testWidgets('one declared method: no chooser, the buttons stop at the budget', (tester) async {
      final setup = await pumpWizard(tester, methods: const [inventedPointBuy]);
      await _toAbilities(tester);

      expect(find.byKey(const Key('wizard-method')), findsNothing);
      expect(wizardText(tester, 'wizard-method-name'), 'Invented buy');
      expect(find.text('Points left: 12 / 12'), findsOneWidget);
      expect(wizardText(tester, 'wizard-pb-score-str'), '6');
      await wizardPlus(tester, 'str', 5);
      await wizardPlus(tester, 'dex', 5);
      await wizardPlus(tester, 'con', 2);
      expect(find.text('Points left: 0 / 12'), findsOneWidget);
      expect(wizardText(tester, 'wizard-pb-score-str'), '11');
      expect(wizardText(tester, 'wizard-pb-score-con'), '8');
      expect(
        tester.widget<IconButton>(find.byKey(const Key('wizard-pb-plus-int'))).onPressed,
        isNull,
      );

      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
      final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
      final patch = state.toPatch().toJson();
      expect(patch['abilityScoreMethod'], 'test-buy');
      expect(patch['baseAbilities'], {
        'str': 11,
        'dex': 11,
        'con': 8,
        'int': 6,
        'wis': 6,
        'cha': 6,
      });
    });

    testWidgets('the preview adds the racial bonus and shows the modifier', (tester) async {
      await pumpWizard(tester, methods: const [inventedPointBuy]);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));
      await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-wizard')));
      await wizardNext(tester);
      await wizardPlus(tester, 'int', 4);

      expect(wizardText(tester, 'wizard-final-int'), '11 (+0) · race +1');
      expect(wizardText(tester, 'wizard-final-dex'), '8 (-1) · race +2');
      expect(wizardText(tester, 'wizard-final-str'), '6 (-2)');
    });

    test('array: repeated values are separate slots and a slot is not reused', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      const args = (campaignId: 'c1', ownerUserId: null);
      final controller = container.read(characterWizardControllerProvider(args).notifier);
      controller.setAbilityMethods(const [inventedArray]);

      controller.assignArray('str', 0);
      controller.assignArray('dex', 1);
      controller.assignArray('con', 0);

      final state = container.read(characterWizardControllerProvider(args));
      expect(state.arrayScores, {'dex': 1, 'con': 0});
      expect(state.abilities, {'dex': 9, 'con': 9});
    });
  });
}
