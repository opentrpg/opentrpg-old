import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/character_wizard_page.dart';

import 'wizard_fixtures.dart';

void main() {
  group('spells and step rail', () {
    testWidgets('appears for a wizard and limits cantrips and spells to level 1', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);
      expect(find.byKey(const Key('wizard-dot-spells')), findsOneWidget);
      expect(find.text('Step 5 of 10 · Background and proficiencies'), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardNext(tester);
      await wizardNext(tester);

      expect(find.byKey(const Key('step-spells')), findsOneWidget);
      expect(find.text('Cantrips 0/3'), findsOneWidget);
      expect(find.text('Spellbook 0/6'), findsOneWidget);
      expect(find.text('Prepared 0/4'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('wizard-pick-cantrips')));
      for (final spell in ['fire-bolt', 'light', 'mage-hand', 'ray-of-frost']) {
        await wizardTap(tester, find.byKey(Key('picker-spell-$spell')));
      }
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      expect(find.text('Cantrips 3/3'), findsOneWidget);
      expect(find.byKey(const Key('spell-ray-of-frost')), findsNothing);
      expect(
        tester.widget<TextButton>(find.byKey(const Key('wizard-pick-cantrips'))).onPressed,
        isNull,
      );

      await wizardTap(tester, find.byKey(const Key('wizard-pick-spells')));
      expect(find.byKey(const Key('picker-spell-fire-bolt')), findsNothing);
      await wizardTap(tester, find.byKey(const Key('picker-spell-magic-missile')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      expect(find.text('Spellbook 1/6'), findsOneWidget);
      expect(find.text('Prepared 1/4'), findsOneWidget);

      await wizardTap(
        tester,
        find.descendant(
          of: find.byKey(const Key('spell-magic-missile')),
          matching: find.byIcon(Icons.clear),
        ),
      );
      expect(find.text('Spellbook 0/6'), findsOneWidget);
      expect(find.text('Prepared 0/4'), findsOneWidget);
    });

    testWidgets('the wizard chooses 6 for the book and prepares only some', (tester) async {
      final setup = await pumpWizard(tester);
      await wizardToBackground(tester);
      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardNext(tester);
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-pick-spells')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-magic-missile')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-shield')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      expect(find.text('Spellbook 2/6'), findsOneWidget);
      expect(find.text('Prepared 2/4'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('prepare-shield')));
      expect(find.text('Prepared 1/4'), findsOneWidget);
      expect(find.text('Spellbook 2/6'), findsOneWidget);

      await wizardTap(
        tester,
        find.descendant(
          of: find.byKey(const Key('spell-magic-missile')),
          matching: find.byIcon(Icons.clear),
        ),
      );
      expect(find.text('Prepared 0/4'), findsOneWidget);
      expect(find.byKey(const Key('prepare-magic-missile')), findsNothing);

      await wizardTap(tester, find.byKey(const Key('prepare-shield')));
      expect(find.text('Prepared 1/4'), findsOneWidget);
      final state = ProviderScope.containerOf(tester.element(find.byType(CharacterWizardPage)))
          .read(characterWizardControllerProvider(wizardArgs));
      final spells = {for (final s in state.toPatch().spells!) s.spellIndex: s.isPrepared};
      expect(spells, {'shield': true});
      expect(setup.characters.created, isEmpty);
    });
  });
}
