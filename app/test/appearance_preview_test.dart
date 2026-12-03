import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';

import 'appearance_fixtures.dart';

void main() {
  setUp(() => AppFonts.active = AppFontSet.standard);

  group('palettes, fonts and surfaces', () {
    testWidgets('the preview changes when choosing palette and font', (tester) async {
      await pumpAppearancePage(tester, await appearancePrefs());

      expect(previewFill(tester), AppPalette.ember.dark.obsidian);
      expect(previewTitleStyle(tester).fontFamily, 'Cinzel');
      expect(
        tester.widget<AppIcon>(find.byKey(const Key('appearance-preview-class-icon'))).color,
        readableClassAccent(sampleWizardColor, AppPalette.ember.dark),
      );

      await tapAppearance(tester, 'palette-graphite');
      expect(previewFill(tester), AppPalette.graphite.dark.obsidian);

      await tapAppearance(tester, 'title-font-almendra');
      expect(previewTitleStyle(tester).fontFamily, 'Almendra');

      await tapAppearance(tester, 'title-font-sameAsBody');
      await tapAppearance(tester, 'body-font-lora');
      expect(previewTitleStyle(tester).fontFamily, 'Lora');

      await tapAppearance(tester, 'appearance-theme-light');
      expect(previewFill(tester), AppPalette.graphite.light.obsidian);

      await tapAppearance(tester, 'appearance-class-colors');
      expect(
        tester.widget<AppIcon>(find.byKey(const Key('appearance-preview-class-icon'))).color,
        AppPalette.graphite.light.ember,
      );

      final grain = find.descendant(
        of: find.byKey(const Key('appearance-preview-area')),
        matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is StyleGridPainter),
      );
      expect(grain, findsOneWidget);
      await tapAppearance(tester, 'appearance-textures');
      expect(grain, findsNothing);
    });

    testWidgets(
      'the meanings show once, under the palettes, and the class switch says what it paints',
      (tester) async {
        await pumpAppearancePage(tester, await appearancePrefs());
        for (final meaning in ['damage', 'healing', 'magic', 'pending']) {
          expect(find.byKey(Key('appearance-meaning-$meaning')), findsOneWidget);
        }
        expect(
          find.descendant(
            of: find.byKey(const Key('palette-ember')),
            matching: find.text('Damage'),
          ),
          findsNothing,
        );
        expect(find.text('Class color on the sheet'), findsOneWidget);
        expect(find.text('Stripe and icon'), findsOneWidget);
      },
    );

    testWidgets('the preview StatValue opens its breakdown', (tester) async {
      await pumpAppearancePage(tester, await appearancePrefs());
      await tester.tap(find.byKey(const Key('stat-preview.ac')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
      expect(find.text('Ring of protection'), findsOneWidget);
    });
  });
}
