import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/settings/ui/appearance_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

Future<SharedPreferences> appearancePrefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> pumpAppearancePage(WidgetTester tester, SharedPreferences? prefs) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [dnd5eSystemsOverride(), localPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(theme: AppTheme.dark(), home: const AppearancePage()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapAppearance(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Set<T> selectedSegments<T>(WidgetTester tester, String key) => tester
    .widget<SegmentedButton<T>>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(SegmentedButton<T>)),
    )
    .selected;

Color previewFill(WidgetTester tester) => tester
    .widgetList<Material>(
      find.descendant(
        of: find.byKey(const Key('appearance-preview')),
        matching: find.byType(Material),
      ),
    )
    .map((m) => m.color)
    .whereType<Color>()
    .first;

TextStyle previewTitleStyle(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('appearance-preview-title'))).style!;
