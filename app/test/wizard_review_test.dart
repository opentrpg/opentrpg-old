import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'wizard_fixtures.dart';

void main() {
  group('submit', () {
    Future<void> toReview(WidgetTester tester) async {
      await wizardToBackground(tester);
      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-add-item')));
      await wizardTap(tester, find.byKey(const Key('item-dagger')));
      await wizardTap(tester, find.byKey(const Key('item-dagger')));
      await wizardTap(tester, find.byKey(const Key('item-rope')));
      await wizardTap(tester, find.byKey(const Key('wizard-item-done')));
      expect(find.text('Quantity: 2'), findsOneWidget);
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-pick-cantrips')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-fire-bolt')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-light')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      await wizardTap(tester, find.byKey(const Key('wizard-pick-spells')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-magic-missile')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-review')), findsOneWidget);
    }

    testWidgets('the review names the invalid step, marks it and "Edit" leads to it', (
      tester,
    ) async {
      final setup = await pumpWizard(tester);
      await toReview(tester);
      expect(find.byKey(const Key('wizard-error')), findsNothing);

      setup.container
          .read(characterWizardControllerProvider(wizardArgs).notifier)
          .toggleSkill('history');
      await tester.pumpAndSettle();

      expect(
        wizardText(tester, 'wizard-error'),
        'Background and proficiencies: elige 2 habilidades',
      );
      expect(find.byKey(const Key('review-error-background')), findsOneWidget);
      expect(find.byKey(const Key('review-error-race')), findsNothing);
      final card = tester.widget<Card>(find.byKey(const Key('review-background')));
      final error = Theme.of(tester.element(find.byKey(const Key('step-review'))))
          .colorScheme
          .error;
      expect((card.shape! as RoundedRectangleBorder).side.color, error);

      await wizardTap(tester, find.byKey(const Key('wizard-submit')));
      expect(setup.characters.created, isEmpty);
      expect(find.byKey(const Key('step-review')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('review-edit-background')));
      expect(find.byKey(const Key('step-background')), findsOneWidget);
      expect(wizardText(tester, 'wizard-error'), 'Elige 2 habilidades');
      expect(
        tester.widget<Text>(find.byKey(const Key('wizard-skills-counter'))).style?.color,
        error,
      );

      await wizardTap(tester, find.byKey(const Key('skill-history')));
      expect(find.byKey(const Key('wizard-error')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('wizard-skills-counter'))).style?.color,
        isNot(error),
      );
    });

    testWidgets(
      'changing class from the review shows the error when going back to the background',
      (tester) async {
        await pumpWizard(tester);
        await toReview(tester);

        await wizardTap(tester, find.byKey(const Key('review-edit-classChoice')));
        await wizardTap(tester, find.byKey(const Key('class-fighter')));
        await wizardNext(tester);
        expect(find.byKey(const Key('step-abilities')), findsOneWidget);
        expect(find.byKey(const Key('wizard-error')), findsNothing);
        await wizardNext(tester);

        expect(find.byKey(const Key('step-background')), findsOneWidget);
        expect(wizardText(tester, 'wizard-error'), 'Elige 2 habilidades');
        final error = Theme.of(tester.element(find.byKey(const Key('step-background'))))
            .colorScheme
            .error;
        expect(
          tester.widget<Text>(find.byKey(const Key('wizard-skills-counter'))).style?.color,
          error,
        );
      },
    );

    testWidgets('a 400 shows the server detail and its field errors', (tester) async {
      final setup = await pumpWizard(tester);
      await toReview(tester);
      setup.characters.error = dioError(
        400,
        data: {
          'title': 'Datos no válidos.',
          'status': 400,
          'detail': '<arcana> no es una opción de <Pericia>.',
          'errors': {
            'Choices': ['Falta 1 elección.'],
          },
        },
      );

      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(
        wizardText(tester, 'wizard-submit-error'),
        '<arcana> no es una opción de <Pericia>.\nFalta 1 elección.',
      );
      expect(find.byKey(const Key('step-review')), findsOneWidget);

      setup.characters.error = dioError(400);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));
      expect(
        wizardText(tester, 'wizard-submit-error'),
        'The data sent is not valid for this character.',
      );
    });

    testWidgets('a server error is shown and the wizard stays', (tester) async {
      final setup = await pumpWizard(tester);
      await toReview(tester);
      setup.characters.error = dioError(500);

      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(find.byKey(const Key('wizard-submit-error')), findsOneWidget);
      expect(find.byKey(const Key('step-review')), findsOneWidget);
      expect(setup.characters.created, isEmpty);

      setup.characters.error = null;
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));
      expect(setup.characters.created, hasLength(1));
      expect(locationOf(setup.router), AppRoutes.character('new1'));
    });
  });
}
