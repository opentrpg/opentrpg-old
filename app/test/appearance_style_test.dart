import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';

import 'helpers/fakes.dart';
import 'appearance_fixtures.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byKey(const Key('settings-appearance'))));

void main() {
  setUp(() => AppFonts.active = AppFontSet.standard);

  group('style', () {
    testWidgets('Notebook by default; Signage is chosen, stored and kept', (tester) async {
      final prefs = await appearancePrefs();
      await pumpAppearancePage(tester, prefs);

      expect(find.text('Style'), findsNothing);
      expect(find.text('STYLE'), findsOneWidget);
      expect(find.text('Notebook'), findsOneWidget);
      expect(find.text('Signage'), findsOneWidget);
      expect(find.byKey(const Key('appearance-style-sample-notebook')), findsOneWidget);
      expect(find.byKey(const Key('appearance-style-sample-signage')), findsOneWidget);
      expect(_container(tester).read(appearanceProvider).style.kind, AppStyleKind.notebook);

      await tapAppearance(tester, 'appearance-style-signage');

      final settings = _container(tester).read(appearanceProvider);
      expect(settings.styleKind, AppStyleKind.signage);
      expect(settings.style, const AppStyle(kind: AppStyleKind.signage));
      expect(prefs.getString(styleKindKey), 'signage');
      final semantics = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byKey(const Key('appearance-style-signage')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.selected, isTrue);

      final container = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(container.read(appearanceProvider).style.kind, AppStyleKind.signage);

      container.read(appearanceProvider.notifier).reset();
      expect(container.read(appearanceProvider).styleKind, AppStyleKind.notebook);
      expect(prefs.getString(styleKindKey), isNull);
    });

    test('an unknown stored style falls back to Notebook', () async {
      final prefs = await appearancePrefs({styleKindKey: 'gothic'});
      final container = ProviderContainer(
        overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(container.read(appearanceProvider).styleKind, AppStyleKind.notebook);
    });
  });
}
