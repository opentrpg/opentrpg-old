import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/rendering.dart';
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

    testWidgets('submit in equipment mode: items and fixed background gold; the pack is '
        'descompone en su contenido', (tester) async {
      final setup = await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-option-0-0')));
      await pickTwoWeapons(tester);
      await toReview(tester);
      expect(find.text('Starting gold: 15 gp'), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(setup.inventory.added.map((a) => (a.templateId, a.quantity)).toList(), [
        ('rope', 1),
        ('dagger', 2),
        ('holy-symbol', 1),
        ('chain-mail', 1),
        ('longsword', 1),
        ('battleaxe', 1),
      ]);
      expect(setup.characters.patches.single.copperPieces, 1500);
    });

    testWidgets('submit in gold mode without keeping the background', (tester) async {
      final setup = await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-mode-gold')));
      await tester.enterText(find.byKey(const Key('equipment-gold-roll')), '12');
      await tester.pumpAndSettle();
      await toReview(tester);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(setup.inventory.added, isEmpty);
      expect(setup.characters.patches.single.copperPieces, 12000);
    });

    testWidgets('submit in gold mode keeping the background equipment', (tester) async {
      final setup = await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-mode-gold')));
      await tester.enterText(find.byKey(const Key('equipment-gold-roll')), '12');
      await tester.pumpAndSettle();
      await wizardTap(tester, find.byKey(const Key('equipment-keep-background')));
      await toReview(tester);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(setup.inventory.added.map((a) => (a.templateId, a.quantity)).toList(), [
        ('holy-symbol', 1),
      ]);
      expect(setup.characters.patches.single.copperPieces, 13500);
    });

    testWidgets('changing class resets the equipment choices', (tester) async {
      final setup = await toEquipment(tester);
      await wizardTap(tester, find.byKey(const Key('equipment-option-0-0')));
      final controller = setup.container.read(
        characterWizardControllerProvider(wizardArgs).notifier,
      );
      expect(controller.state.equipmentOptions, isNotEmpty);

      await controller.selectClass('wizard');
      expect(controller.state.equipmentOptions, isEmpty);
      expect(controller.state.categoryPicks, isEmpty);
      expect(controller.state.goldRoll, isNull);
    });

    testWidgets('without structured equipment the usual text is shown', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester, classIndex: 'fighter');
      await wizardTap(tester, find.byKey(const Key('skill-athletics')));
      await wizardTap(tester, find.byKey(const Key('skill-perception')));
      await wizardNext(tester);

      expect(find.byKey(const Key('wizard-class-equipment')), findsOneWidget);
      expect(find.byKey(const Key('equipment-mode-kit')), findsNothing);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-review')), findsOneWidget);
    });
  });
}
