import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/ui/item_detail_page.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('detail of what is chosen', () {
    testWidgets('skills and languages show their description without being chosen', (tester) async {
      final setup = await pumpWizard(tester);
      await wizardToBackground(tester);
      expect(find.byKey(const Key('skill-info-arcana')), findsOneWidget);
      expect(find.byKey(const Key('skill-info-history')), findsNothing);
      expect(find.byKey(const Key('lang-info-Elvish')), findsOneWidget);
      expect(find.byKey(const Key('lang-info-Dwarvish')), findsNothing);

      await wizardTap(tester, find.byKey(const Key('skill-info-arcana')));
      final skillSheet = find.byKey(const Key('skill-sheet-arcana'));
      expect(skillSheet, findsOneWidget);
      expect(find.descendant(of: skillSheet, matching: find.text('Arcana')), findsOneWidget);
      expect(
        find.descendant(of: skillSheet, matching: find.text('Ability: Intelligence')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: skillSheet,
          matching: find.text('Your Intelligence (Arcana) check measures your lore.'),
        ),
        findsOneWidget,
      );
      Navigator.of(tester.element(skillSheet)).pop();
      await tester.pumpAndSettle();
      expect(setup.container.read(characterWizardControllerProvider(wizardArgs)).skills, isEmpty);

      await wizardTap(tester, find.byKey(const Key('lang-info-Elvish')));
      final languageSheet = find.byKey(const Key('lang-sheet-Elvish'));
      expect(languageSheet, findsOneWidget);
      expect(find.descendant(of: languageSheet, matching: find.text('Elvish')), findsOneWidget);
      expect(
        find.descendant(of: languageSheet, matching: find.text('Standard; Script: Elvish')),
        findsOneWidget,
      );
    });

    testWidgets('the chosen background shows its feature', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);
      expect(find.byKey(const Key('wizard-background-feature')), findsNothing);

      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      final feature = find.byKey(const Key('wizard-background-feature'));
      expect(feature, findsOneWidget);
      expect(
        find.descendant(of: feature, matching: find.text('Shelter of the Faithful')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: feature,
          matching: find.text('You command the respect of those who share your faith.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the equipment opens the detail of the items', (tester) async {
      await pumpWizard(tester, structured: true);
      await wizardToBackground(tester, classIndex: 'fighter');
      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('skill-athletics')));
      await wizardTap(tester, find.byKey(const Key('skill-perception')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('detail-item-dagger')));
      expect(find.byType(ItemDetailPage), findsOneWidget);
      expect(find.text('Dagger'), findsWidgets);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);

      expect(find.byKey(const Key('detail-item-chain-mail')), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('equipment-option-1-1')));
      expect(find.byKey(const Key('equipment-category-picker')), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('equipment-category-item-battleaxe')));
      await wizardTap(tester, find.byKey(const Key('detail-item-longsword')));
      expect(find.byType(ItemDetailPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('equipment-category-picker')), findsOneWidget);
      expect(find.text('Choose 2: 1 of 2'), findsOneWidget);
    });
  });
}
