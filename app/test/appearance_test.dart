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

  group('appearance settings', () {
    test('defaults: dark theme, normal text and all animations', () async {
      final container = ProviderContainer(
        overrides: [
          dnd5eSystemsOverride(),
          localPreferencesProvider.overrideWithValue(await appearancePrefs()),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appearanceProvider), const AppearanceSettings());
      expect(container.read(appearanceProvider).themeMode, ThemeMode.dark);
      expect(container.read(appearanceProvider).textSize, TextSizePreference.normal);
      expect(container.read(motionSettingsProvider), MotionPreference.all);
    });

    test('reads what is stored and ignores unknown values', () async {
      final prefs = await appearancePrefs({
        themeModeKey: 'system',
        textSizeKey: 'enorme',
        motionPreferenceKey: 'reduced',
      });
      final container = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(appearanceProvider).themeMode, ThemeMode.system);
      expect(container.read(appearanceProvider).textSize, TextSizePreference.normal);
      expect(container.read(motionSettingsProvider), MotionPreference.reduced);
    });

    test('without storage it works in memory', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(appearanceProvider.notifier).selectThemeMode(ThemeMode.light);
      container.read(motionSettingsProvider.notifier).select(MotionPreference.reduced);

      expect(container.read(appearanceProvider).themeMode, ThemeMode.light);
      expect(container.read(motionSettingsProvider), MotionPreference.reduced);
    });
  });
}
