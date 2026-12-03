import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';

import 'helpers/fakes.dart';
import 'appearance_fixtures.dart';

void main() {
  setUp(() => AppFonts.active = AppFontSet.standard);

  group('palettes, fonts and surfaces', () {
    test('the defaults are Nebulosa, Cinzel and Atkinson Hyperlegible Next', () {
      const settings = AppearanceSettings();
      expect(settings.palette, AppPalette.ember);
      expect(settings.titleFont, TitleFont.cinzel);
      expect(settings.bodyFont, BodyFont.atkinsonHyperlegibleNext);
      expect(settings.classColors, isTrue);
      expect(settings.textures, isTrue);
      expect(settings.fonts, AppFontSet.standard);
      expect(settings.style, AppStyle.standard);
      expect(TextSizePreference.extraLarge.scale, 1.4);
    });

    test('reads what is stored and ignores unknown keys or keys of another type', () async {
      final known = ProviderContainer(
        overrides: [
          dnd5eSystemsOverride(),
          localPreferencesProvider.overrideWithValue(
            await appearancePrefs({
              paletteKey: 'graphite',
              titleFontKey: 'imFellEnglish',
              bodyFontKey: 'system',
              classColorsKey: false,
              texturesKey: false,
              textSizeKey: 'extraLarge',
            }),
          ),
        ],
      );
      addTearDown(known.dispose);
      expect(
        known.read(appearanceProvider),
        const AppearanceSettings(
          palette: AppPalette.graphite,
          titleFont: TitleFont.imFellEnglish,
          bodyFont: BodyFont.system,
          classColors: false,
          textures: false,
          textSize: TextSizePreference.extraLarge,
        ),
      );

      final unknown = ProviderContainer(
        overrides: [
          dnd5eSystemsOverride(),
          localPreferencesProvider.overrideWithValue(
            await appearancePrefs({
              paletteKey: 'neon',
              titleFontKey: 'Comic',
              bodyFontKey: '',
              classColorsKey: 'no',
              texturesKey: 'off',
            }),
          ),
        ],
      );
      addTearDown(unknown.dispose);
      expect(unknown.read(appearanceProvider), const AppearanceSettings());
    });

    testWidgets('every option is saved, survives a restart and Reset undoes it', (tester) async {
      final prefs = await appearancePrefs();
      await pumpAppearancePage(tester, prefs);

      await tapAppearance(tester, 'palette-graphite');
      await tapAppearance(tester, 'title-font-cinzel');
      await tapAppearance(tester, 'body-font-atkinsonHyperlegibleNext');
      await tapAppearance(tester, 'appearance-text-xlarge');
      await tapAppearance(tester, 'appearance-class-colors');
      await tapAppearance(tester, 'appearance-textures');
      await tapAppearance(tester, 'appearance-theme-light');
      await tapAppearance(tester, 'appearance-motion-reduced');

      expect(prefs.getString(paletteKey), 'graphite');
      expect(prefs.getString(titleFontKey), 'cinzel');
      expect(prefs.getString(bodyFontKey), 'atkinsonHyperlegibleNext');
      expect(prefs.getString(textSizeKey), 'extraLarge');
      expect(prefs.getBool(classColorsKey), isFalse);
      expect(prefs.getBool(texturesKey), isFalse);
      expect(selectedSegments<TextSizePreference>(tester, 'appearance-text-size'), {
        TextSizePreference.extraLarge,
      });
      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('appearance-class-colors'))).value,
        isFalse,
      );

      final restarted = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(restarted.dispose);
      expect(
        restarted.read(appearanceProvider),
        const AppearanceSettings(
          themeMode: ThemeMode.light,
          palette: AppPalette.graphite,
          titleFont: TitleFont.cinzel,
          bodyFont: BodyFont.atkinsonHyperlegibleNext,
          textSize: TextSizePreference.extraLarge,
          classColors: false,
          textures: false,
        ),
      );
      expect(restarted.read(motionSettingsProvider), MotionPreference.reduced);

      await tester.tap(find.byKey(const Key('appearance-reset')));
      await tester.pumpAndSettle();
      expect(find.text('Customization reset.'), findsOneWidget);
      for (final key in [...appearanceKeys, motionPreferenceKey]) {
        expect(prefs.containsKey(key), isFalse, reason: key);
      }
      final afterReset = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(afterReset.dispose);
      expect(afterReset.read(appearanceProvider), const AppearanceSettings());
      expect(afterReset.read(motionSettingsProvider), MotionPreference.all);
      expect(selectedSegments<ThemeMode>(tester, 'appearance-theme'), {ThemeMode.system});
    });
  });
}
