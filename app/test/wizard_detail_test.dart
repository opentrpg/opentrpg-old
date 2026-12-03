import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/ui/race_detail_page.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('detail of what is chosen', () {
    testWidgets('the cantrip picker opens the detail and comes back with the choice intact', (
      tester,
    ) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);
      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardNext(tester);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-spells')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('wizard-pick-cantrips')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-light')));
      await wizardTap(tester, find.byKey(const Key('detail-spell-fire-bolt')));
      expect(find.byType(SpellDetailPage), findsOneWidget);
      expect(
        find.text('You hurl a mote of fire at a creature or object within range.'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SpellDetailPage), findsNothing);
      Checkbox box(String key) => tester.widget<Checkbox>(
        find.descendant(of: find.byKey(Key(key)), matching: find.byType(Checkbox)),
      );
      expect(box('picker-spell-light').value, isTrue);
      expect(box('picker-spell-fire-bolt').value, isFalse);

      await wizardTap(tester, find.byKey(const Key('picker-spell-fire-bolt')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      expect(find.text('Cantrips 2/3'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('spell-fire-bolt')));
      expect(find.byType(SpellDetailPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Cantrips 2/3'), findsOneWidget);
    });

    testWidgets('the race card opens its detail without choosing it', (tester) async {
      final setup = await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('detail-race-elf')));
      expect(find.byType(RaceDetailPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('step-race')), findsOneWidget);
      expect(setup.container.read(characterWizardControllerProvider(wizardArgs)).raceIndex, isNull);
    });

    testWidgets('the subrace opens its detail without choosing it', (tester) async {
      final setup = await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));

      await wizardTap(tester, find.byKey(const Key('detail-subrace-high-elf')));
      expect(find.byKey(const Key('subrace-detail-high-elf')), findsOneWidget);
      expect(find.text('High Elf'), findsWidgets);
      expect(find.text('A keen mind and a mastery of basic magic.'), findsOneWidget);
      expect(find.text('Elf Weapon Training'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('step-race')), findsOneWidget);
      expect(
        setup.container.read(characterWizardControllerProvider(wizardArgs)).subraceIndex,
        isNull,
      );
    });

    testWidgets('the info button of the background opens its detail', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);
      final none = find.byKey(const Key('detail-background-none'));
      expect(
        tester
            .widget<IconButton>(find.descendant(of: none, matching: find.byType(IconButton)))
            .onPressed,
        isNull,
      );

      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('detail-background-acolyte')));
      expect(find.byKey(const Key('background-detail-acolyte')), findsOneWidget);
      expect(find.text('Shelter of the Faithful'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('step-background')), findsOneWidget);
    });
  });
}
