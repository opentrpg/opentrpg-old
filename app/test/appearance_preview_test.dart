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

      expect(previewFill(tester), AppPalette.ember.dark.stone);
      expect(previewTitleStyle(tester).fontFamily, 'Cinzel');
      expect(
        tester.widget<AppIcon>(find.byKey(const Key('appearance-preview-class-icon'))).color,
        readableClassAccent(classThemeOf('wizard').accentDark, AppPalette.ember.dark),
      );

      await tapAppearance(tester, 'palette-graphite');
      expect(previewFill(tester), AppPalette.graphite.dark.stone);

      await tapAppearance(tester, 'title-font-almendra');
      expect(previewTitleStyle(tester).fontFamily, 'Almendra');

      await tapAppearance(tester, 'title-font-sameAsBody');
      await tapAppearance(tester, 'body-font-lora');
      expect(previewTitleStyle(tester).fontFamily, 'Lora');

      await tapAppearance(tester, 'appearance-theme-light');
      expect(previewFill(tester), AppPalette.graphite.light.stone);

      await tapAppearance(tester, 'appearance-class-colors');
      expect(
        tester.widget<AppIcon>(find.byKey(const Key('appearance-preview-class-icon'))).color,
        AppPalette.graphite.light.ember,
      );

      final grain = find.descendant(
        of: find.byKey(const Key('appearance-preview-area')),
        matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is GrainPainter),
      );
      expect(grain, findsOneWidget);
      await tapAppearance(tester, 'appearance-textures');
      expect(grain, findsNothing);
    });

    testWidgets('Onyx recommends turning off the class colours', (tester) async {
      await pumpAppearancePage(tester, await appearancePrefs());
      expect(find.textContaining('it is recommended to turn it off'), findsNothing);
      await tapAppearance(tester, 'palette-graphite');
      expect(find.textContaining('With Onyx it is recommended to turn it off'), findsOneWidget);
    });

    testWidgets('the preview StatValue opens its breakdown', (tester) async {
      await pumpAppearancePage(tester, await appearancePrefs());
      await tester.tap(find.byKey(const Key('stat-preview.ac')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
      expect(find.text('Ring of protection'), findsOneWidget);
    });
  });
}
