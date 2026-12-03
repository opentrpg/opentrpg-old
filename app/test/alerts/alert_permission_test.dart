import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/settings/data/alert_permission_prompt.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';

Future<ProviderContainer> _start(AlertProbe probe, SharedPreferences prefs) async {
  final container = ProviderContainer(
    overrides: [
      ...probe.overrides,
      localPreferencesProvider.overrideWithValue(prefs),
      alertPromptPlatformProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Not now offers the screen once more on a later start, then never', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final probe = AlertProbe(permitted: false);

    for (final expected in [true, true, false]) {
      final prompt = (await _start(probe, prefs)).read(alertPermissionPromptProvider.notifier);
      expect(await prompt.claim(), expected);
      expect(await prompt.claim(), isFalse);
      if (expected) prompt.notNow();
    }
    expect(probe.sink.permissionRequests, 0);
  });

  test('Turn on asks the system once and the screen never comes back', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final probe = AlertProbe(permitted: false);

    final first = (await _start(probe, prefs)).read(alertPermissionPromptProvider.notifier);
    expect(await first.claim(), isTrue);
    await first.turnOn();
    final again = (await _start(probe, prefs)).read(alertPermissionPromptProvider.notifier);

    expect(probe.sink.permissionRequests, 1);
    expect(await again.claim(), isFalse);
  });

  test('no screen without the platform concept or with the permission granted', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [...AlertProbe().overrides, localPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(await container.read(alertPermissionPromptProvider.notifier).claim(), isFalse);
    final granted = await _start(AlertProbe(), prefs);
    expect(await granted.read(alertPermissionPromptProvider.notifier).claim(), isFalse);
  });

  testWidgets('after signing in the screen shows before the system dialog', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final probe = AlertProbe(permitted: false);
    await pumpRealApp(
      tester,
      location: '/',
      overrides: [
        ...probe.overrides,
        localPreferencesProvider.overrideWithValue(prefs),
        alertPromptPlatformProvider.overrideWithValue(true),
      ],
    );

    expect(find.byKey(const Key('alert-permission-page')), findsOneWidget);
    expect(find.text('Table alerts'), findsOneWidget);
    expect(
      find.text(
        'We let you know when the DM levels you up, writes to you or approves what you asked for.',
      ),
      findsOneWidget,
    );
    expect(probe.sink.permissionRequests, 0);

    await tester.tap(find.byKey(const Key('alert-permission-turn-on')));
    await tester.pumpAndSettle();

    expect(probe.sink.permissionRequests, 1);
    expect(find.byKey(const Key('alert-permission-page')), findsNothing);
  });
}
