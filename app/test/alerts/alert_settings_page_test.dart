import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';

void main() {
  testWidgets('the profile opens the alert settings with every row and group', (tester) async {
    final probe = AlertProbe(permitted: false);
    await pumpRealApp(tester, location: '/profile', overrides: probe.overrides);

    await tester.tap(find.byKey(const Key('home-alerts')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings-alerts')), findsOneWidget);
    expect(find.text('System notifications are off'), findsOneWidget);
    for (final kind in AlertKind.values) {
      await tester.scrollUntilVisible(
        find.byKey(Key('alert-settings-event-${kind.name}')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('alert-settings-pack-sounds')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final pack = tester.widget<SwitchListTile>(find.byKey(const Key('alert-settings-pack-sounds')));
    expect(pack.value, isFalse);
  });

  testWidgets('switches change the stored settings and Turn on asks the system', (tester) async {
    final probe = AlertProbe(permitted: false);
    await pumpRealApp(tester, location: '/settings/alerts', overrides: probe.overrides);

    await tester.tap(find.byKey(const Key('alert-settings-turn-on')));
    await tester.pumpAndSettle();
    expect(probe.sink.permissionRequests, 1);
    expect(probe.sink.settingsOpened, 1);

    await tester.scrollUntilVisible(
      find.byKey(const Key('alert-settings-game-sounds')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('alert-settings-game-sounds')));
    await tester.pumpAndSettle();

    final cue = tester.widget<SwitchListTile>(find.byKey(const Key('alert-settings-cue-spend')));
    expect(cue.onChanged, isNull);
  });
}
