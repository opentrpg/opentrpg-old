import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'appearance_fixtures.dart';

void main() {
  setUp(() => AppFonts.active = AppFontSet.standard);

  group('Customization screen', () {
    testWidgets('shows the three options with the default values', (tester) async {
      await pumpAppearancePage(tester, await appearancePrefs());

      expect(find.byKey(const Key('settings-appearance')), findsOneWidget);
      expect(find.text('Customization'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('Large'), findsOneWidget);
      expect(find.text('Extra large'), findsOneWidget);
      for (final palette in AppPalette.values) {
        expect(find.byKey(Key('palette-${palette.name}')), findsOneWidget);
      }
      for (final font in TitleFont.values) {
        expect(find.byKey(Key('title-font-${font.name}')), findsOneWidget);
      }
      for (final font in BodyFont.values) {
        expect(find.byKey(Key('body-font-${font.name}')), findsOneWidget);
      }
      expect(find.text('Onyx'), findsOneWidget);
      expect(find.text('Same as the text'), findsOneWidget);
      expect(find.text('System font'), findsOneWidget);
      expect(find.byKey(const Key('appearance-reset')), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Reduced'), findsOneWidget);
      expect(find.byKey(const Key('appearance-preview')), findsOneWidget);
      expect(selectedSegments<ThemeMode>(tester, 'appearance-theme'), {ThemeMode.system});
      final modes = tester.widget<SegmentedButton<ThemeMode>>(
        find.descendant(
          of: find.byKey(const Key('appearance-theme')),
          matching: find.byType(SegmentedButton<ThemeMode>),
        ),
      );
      expect(modes.segments.first.value, ThemeMode.system);
      expect(selectedSegments<TextSizePreference>(tester, 'appearance-text-size'), {
        TextSizePreference.normal,
      });
      expect(selectedSegments<MotionPreference>(tester, 'appearance-motion'), {
        MotionPreference.all,
      });
    });

    testWidgets('changing the options saves them and they survive a restart', (tester) async {
      final prefs = await appearancePrefs();
      await pumpAppearancePage(tester, prefs);

      await tapAppearance(tester, 'appearance-theme-light');
      await tapAppearance(tester, 'appearance-text-large');
      await tapAppearance(tester, 'appearance-motion-reduced');

      expect(selectedSegments<ThemeMode>(tester, 'appearance-theme'), {ThemeMode.light});
      expect(selectedSegments<TextSizePreference>(tester, 'appearance-text-size'), {
        TextSizePreference.large,
      });
      expect(selectedSegments<MotionPreference>(tester, 'appearance-motion'), {
        MotionPreference.reduced,
      });
      expect(prefs.getString(themeModeKey), 'light');
      expect(prefs.getString(textSizeKey), 'large');
      expect(prefs.getString(motionPreferenceKey), 'reduced');

      final container = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(
        container.read(appearanceProvider),
        const AppearanceSettings(themeMode: ThemeMode.light, textSize: TextSizePreference.large),
      );
      expect(container.read(motionSettingsProvider), MotionPreference.reduced);

      await tapAppearance(tester, 'appearance-theme-system');
      expect(prefs.getString(themeModeKey), 'system');
    });

    testWidgets('the user menu opens Customization', (tester) async {
      final router = await pumpRealApp(tester, location: AppRoutes.home);

      await tester.tap(find.byKey(const Key('nav-profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-appearance')), findsOneWidget);
      await tester.tap(find.byKey(const Key('home-appearance')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings-appearance')), findsOneWidget);
      expect(locationOf(router), AppRoutes.appearance);
    });
  });
}
