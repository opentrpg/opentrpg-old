import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('structured starting equipment', () {
    Future<WizardSetup> toEquipment(WidgetTester tester) async {
      final setup = await pumpWizard(tester, structured: true);
      await wizardToBackground(tester, classIndex: 'fighter');
      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('skill-athletics')));
      await wizardTap(tester, find.byKey(const Key('skill-perception')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      return setup;
    }

    Future<void> pickTwoWeapons(WidgetTester tester) async {
      await wizardTap(tester, find.byKey(const Key('equipment-option-1-1')));
      expect(find.byKey(const Key('equipment-category-picker')), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-longsword')));
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-battleaxe')));
      await wizardTap(tester, find.byKey(const Key('equipment-category-done')));
    }

    Future<void> toReview(WidgetTester tester) async {
      await wizardNext(tester);
      expect(find.byKey(const Key('step-review')), findsOneWidget);
    }

    testWidgets('the equipment mode blocks until every choice is complete', (tester) async {
      await toEquipment(tester);
      expect(find.text('Starting equipment'), findsOneWidget);
      final dagger = find.byKey(const Key('equipment-default-dagger'));
      expect(dagger, findsOneWidget);
      expect(find.descendant(of: dagger, matching: find.text('Quantity: 2')), findsOneWidget);
      expect(find.descendant(of: dagger, matching: find.text('Clase')), findsOneWidget);
      final symbol = find.byKey(const Key('equipment-default-holy-symbol'));
      expect(find.descendant(of: symbol, matching: find.text('Trasfondo')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('equipment-origin-characterClass'))).dy,
        lessThan(tester.getTopLeft(dagger).dy),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('equipment-origin-background'))).dy,
        allOf(greaterThan(tester.getTopLeft(dagger).dy), lessThan(tester.getTopLeft(symbol).dy)),
      );
      expect(find.byKey(const Key('equipment-default-gold-background')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('equipment-choice-0')),
          matching: find.text('Clase'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('equipment-choices-origin-characterClass')), findsOneWidget);
      expect(
        find.descendant(of: dagger, matching: find.byIcon(Icons.delete_outline)),
        findsNothing,
      );
      expect(find.byKey(const Key('equipment-remove-dagger')), findsNothing);
      expect(find.text('Holy Symbol'), findsOneWidget);
      expect(find.text('Choices 0 of 2'), findsOneWidget);

      await wizardNext(tester);
      expect(find.text('Completa todas las elecciones de equipo'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('equipment-option-0-0')));
      expect(find.text('Choices 1 of 2'), findsOneWidget);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      await pickTwoWeapons(tester);
      expect(find.text('Choices 2 of 2'), findsOneWidget);
      await toReview(tester);
    });

    testWidgets('the category picker demands exactly 2 martial weapons', (tester) async {
      final setup = await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-option-1-1')));
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-longsword')));
      expect(find.text('Choose 2: 1 of 2'), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-battleaxe')));
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-halberd')));
      expect(find.text('Choose 2: 2 of 2'), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('equipment-category-done')));

      final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
      expect(state.categoryPicks['1-1-0']!.map((e) => e.templateId), ['longsword', 'battleaxe']);
      expect(state.isChoiceComplete(1), isTrue);
    });

    testWidgets('the summary lists the content of the pack, not the pack', (tester) async {
      await toEquipment(tester);
      expect(find.byKey(const Key('equipment-default-explorers-pack')), findsNothing);
      expect(find.byKey(const Key('equipment-default-rope')), findsOneWidget);
      expect(find.text('Rope'), findsOneWidget);
    });

    testWidgets('"Roll" of the starting gold and of the trinket uses the virtual dice', (
      tester,
    ) async {
      await pumpWizard(tester, structured: true, face: 3);
      await wizardToBackground(tester, classIndex: 'fighter');
      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('skill-athletics')));
      await wizardTap(tester, find.byKey(const Key('skill-perception')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-mode-gold')));
      await wizardTap(tester, find.byKey(const Key('equipment-gold-roll-dice')));
      expect(wizardText(tester, 'equipment-gold-preview'), '× 10 = 150 gp');
      expect(
        tester.widget<TextField>(find.byKey(const Key('equipment-gold-roll'))).controller!.text,
        '15',
      );

      await wizardTap(tester, find.byKey(const Key('trinket-roll-dice')));
      expect(tester.widget<TextField>(find.byKey(const Key('trinket-roll'))).controller!.text, '3');
    });

    testWidgets('the starting gold validates the range and shows the preview', (tester) async {
      await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-mode-gold')));
      expect(find.text('Roll 5d4 and write the result'), findsOneWidget);
      expect(find.byKey(const Key('equipment-option-0-0')), findsNothing);

      await wizardNext(tester);
      expect(find.text('Escribe el resultado de la tirada de oro'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('equipment-gold-roll')), '4');
      await tester.pumpAndSettle();
      expect(find.text('The roll goes from 5 to 20'), findsWidgets);
      expect(find.byKey(const Key('equipment-gold-preview')), findsNothing);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('equipment-gold-roll')), '21');
      await tester.pumpAndSettle();
      expect(find.text('The roll goes from 5 to 20'), findsWidgets);

      await tester.enterText(find.byKey(const Key('equipment-gold-roll')), '12');
      await tester.pumpAndSettle();
      expect(wizardText(tester, 'equipment-gold-preview'), '× 10 = 120 gp');
      expect(
        tester.widget<CheckboxListTile>(find.byKey(const Key('equipment-keep-background'))).value,
        isFalse,
      );
      await toReview(tester);
    });
  });
}
