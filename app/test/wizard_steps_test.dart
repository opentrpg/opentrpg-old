import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/ui/step_rail.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/character_wizard_page.dart';

import 'wizard_fixtures.dart';

void main() {
  group('spells and step rail', () {
    testWidgets('for a fighter the spells step is neither shown nor counted', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester, classIndex: 'fighter');

      expect(find.byKey(const Key('wizard-dot-spells')), findsNothing);
      expect(find.text('Step 5 of 8 · Background and proficiencies'), findsOneWidget);
    });

    testWidgets('changing to a class without spells drops the step from the total', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);
      expect(find.text('Step 5 of 9 · Background and proficiencies'), findsOneWidget);
      expect(find.byKey(const Key('wizard-dot-spells')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('wizard-dot-classChoice')));
      await wizardTap(tester, find.byKey(const Key('class-fighter')));
      expect(find.text('Step 3 of 8 · Class'), findsOneWidget);
      expect(find.byKey(const Key('wizard-dot-spells')), findsNothing);
    });

    testWidgets('the subraces sit right under the chosen race', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-elf')));

      final elf = tester.getRect(find.byKey(const Key('race-elf')));
      final highElf = tester.getRect(find.byKey(const Key('subrace-high-elf')));
      final human = tester.getRect(find.byKey(const Key('race-human')));
      expect(highElf.top, greaterThan(elf.bottom));
      expect(highElf.bottom, lessThan(human.top));
      expect(highElf.left, greaterThan(elf.left));
    });

    for (final width in [400.0, 800.0]) {
      testWidgets('at $width dp each dot of the indicator is tapped at 48 × 48 dp', (tester) async {
        await pumpWizard(tester, size: Size(width, 860));
        await wizardToBackground(tester);
        final cells = find.byWidgetPredicate((w) {
          final key = w.key;
          return key is ValueKey<String> && key.value.startsWith('wizard-dot-');
        });
        expect(cells, findsNWidgets(9));
        for (final element in cells.evaluate()) {
          final size = tester.getSize(find.byWidget(element.widget));
          expect(size.width, greaterThanOrEqualTo(48), reason: '${element.widget.key}');
          expect(size.height, greaterThanOrEqualTo(48), reason: '${element.widget.key}');
        }
        final race = find.byKey(const Key('wizard-dot-race'));
        await tester.ensureVisible(race);
        await tester.pumpAndSettle();
        await tester.tapAt(tester.getTopLeft(race) + const Offset(3, 3));
        await tester.pumpAndSettle();
        expect(find.textContaining('Step 2 of 9'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the step title leaves 12 dp above and 8 below, and the pages are clipped', (
      tester,
    ) async {
      await pumpWizard(tester, size: const Size(400, 860));
      await wizardToBackground(tester);
      final title = tester.getRect(find.byKey(const Key('wizard-step-title')));
      final rail = tester.getRect(find.byType(StepRail));
      final pages = tester.getRect(find.byKey(const Key('wizard-pages')));
      expect(title.top - rail.bottom, closeTo(12, 0.5));
      expect(pages.top - title.bottom, closeTo(8, 0.5));
      final clip = tester.widget<ClipRect>(find.byKey(const Key('wizard-pages')));
      expect(clip.clipBehavior, Clip.hardEdge);
      final step = tester.getRect(find.byKey(const Key('step-background')));
      expect(step.top, greaterThanOrEqualTo(pages.top - 0.5));
    });

    test('each step has its own icon', () {
      final icons = WizardStep.values.map((s) => s.icon).toList();
      expect(icons.toSet().length, icons.length);
    });
  });
}
