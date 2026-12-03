import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'appearance_fixtures.dart';

void main() {
  setUp(() => AppFonts.active = AppFontSet.standard);

  group('the app applies the appearance', () {
    Future<void> pumpApp(WidgetTester tester, SharedPreferences prefs) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dnd5eSystemsOverride(),
            localPreferencesProvider.overrideWithValue(prefs),
            fakeServerConfigOverride(),
            authControllerProvider.overrideWith(
              () => FixedAuthController(AuthSignedIn(makeUser())),
            ),
            fakeCampaignsOverride,
            fakeServerInfoOverride,
            sessionsOverride(FakeSessionsRepository()),
          ],
          child: const OpenTrpgApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('by default it follows the system without scaling the text', (tester) async {
      await pumpApp(tester, await appearancePrefs());

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      final context = tester.element(find.byKey(const Key('home-page')));
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(MediaQuery.textScalerOf(context).scale(10), 10);
      expect(MotionScope.reducedOf(context), isFalse);
    });

    testWidgets('honours light theme, large text and reduced animations', (tester) async {
      await pumpApp(
        tester,
        await appearancePrefs({
          themeModeKey: 'light',
          textSizeKey: 'large',
          motionPreferenceKey: 'reduced',
        }),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
      final context = tester.element(find.byKey(const Key('home-page')));
      expect(Theme.of(context).brightness, Brightness.light);
      expect(MediaQuery.textScalerOf(context).scale(10), closeTo(12, 0.001));
      expect(MotionScope.reducedOf(context), isTrue);
    });

    testWidgets('MaterialApp uses the chosen palette, fonts and surfaces', (tester) async {
      await pumpApp(
        tester,
        await appearancePrefs({
          paletteKey: 'graphite',
          titleFontKey: 'cinzel',
          bodyFontKey: 'atkinsonHyperlegibleNext',
          classColorsKey: false,
          texturesKey: false,
          textSizeKey: 'extraLarge',
        }),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme!.extension<AppTokens>(), same(AppPalette.graphite.light));
      expect(app.darkTheme!.extension<AppTokens>(), same(AppPalette.graphite.dark));
      expect(app.darkTheme!.colorScheme.primary, AppPalette.graphite.dark.ember);
      expect(app.darkTheme!.textTheme.titleLarge!.fontFamily, 'Cinzel');
      expect(app.darkTheme!.textTheme.bodyMedium!.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(app.theme!.textTheme.labelLarge!.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(
        app.darkTheme!.extension<AppStyle>(),
        const AppStyle(classColors: false, textures: false),
      );
      expect(AppTypography.numeric.fontFamily, 'AtkinsonHyperlegibleNext');

      final context = tester.element(find.byKey(const Key('home-page')));
      expect(context.tokens, same(AppPalette.graphite.dark));
      expect(Theme.of(context).scaffoldBackgroundColor, AppPalette.graphite.dark.obsidian);
      expect(context.appStyle.classColors, isFalse);
      expect(MediaQuery.textScalerOf(context).scale(10), closeTo(14, 0.001));
    });

    testWidgets('changing the palette in Customization repaints the app at once', (tester) async {
      final prefs = await appearancePrefs();
      await pumpApp(tester, prefs);
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('home-page'))),
      );

      container.read(appearanceProvider.notifier).selectPalette(AppPalette.forest);
      container.read(appearanceProvider.notifier).selectTitleFont(TitleFont.imFellEnglish);
      await tester.pumpAndSettle();

      final context = tester.element(find.byKey(const Key('home-page')));
      expect(context.tokens, same(AppPalette.forest.dark));
      expect(Theme.of(context).textTheme.titleLarge!.fontFamily, 'IMFellEnglish');
      expect(Theme.of(context).textTheme.titleLarge!.fontWeight, FontWeight.w400);
      expect(prefs.getString(paletteKey), 'forest');
    });
  });
}
