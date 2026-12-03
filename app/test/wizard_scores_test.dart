import 'package:flutter/material.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('scores', () {
    test('point buy: exactly 27 is valid, 28 is not', () {
      const exact = {'str': 15, 'dex': 15, 'con': 15, 'int': 8, 'wis': 8, 'cha': 8};
      const over = {'str': 15, 'dex': 15, 'con': 15, 'int': 9, 'wis': 8, 'cha': 8};
      final abilities = const WizardState().steps.indexOf(WizardStep.abilities);

      expect(const WizardState(pointBuyScores: exact).pointBuySpent, 27);
      expect(const WizardState(pointBuyScores: exact).validate(abilities), isNull);
      expect(const WizardState(pointBuyScores: over).pointBuySpent, 28);
      expect(
        const WizardState(pointBuyScores: over).validate(abilities),
        'Te has pasado de 27 puntos',
      );
    });

    testWidgets('point buy: the buttons stop at 27 points', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-human')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-fighter')));
      await wizardNext(tester);

      expect(find.text('Points left: 27 / 27'), findsOneWidget);
      await wizardPlus(tester, 'str', 7);
      await wizardPlus(tester, 'dex', 7);
      await wizardPlus(tester, 'con', 7);
      expect(find.text('Points left: 0 / 27'), findsOneWidget);
      expect(wizardText(tester, 'wizard-pb-score-str'), '15');
      expect(
        tester.widget<IconButton>(find.byKey(const Key('wizard-pb-plus-int'))).onPressed,
        isNull,
      );

      await wizardNext(tester);
      expect(find.byKey(const Key('step-background')), findsOneWidget);
    });

    testWidgets('the preview adds the racial bonus and shows the modifier', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));
      await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-wizard')));
      await wizardNext(tester);
      await wizardPlus(tester, 'int', 7);

      expect(wizardText(tester, 'wizard-final-int'), '16 (+3) · race +1');
      expect(wizardText(tester, 'wizard-final-dex'), '10 (+0) · race +2');
      expect(wizardText(tester, 'wizard-final-str'), '8 (-1)');
    });

    test('standard array: a value is not repeated', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      const args = (campaignId: 'c1', ownerUserId: null);
      final controller = container.read(characterWizardControllerProvider(args).notifier);

      controller.assignArray('str', 15);
      controller.assignArray('dex', 14);
      controller.assignArray('con', 15);

      final scores = container.read(characterWizardControllerProvider(args)).arrayScores;
      expect(scores, {'dex': 14, 'con': 15});
    });
  });
}
