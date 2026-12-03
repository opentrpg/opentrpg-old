import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/background_connection.dart';
import 'package:opentrpg_core/core/router/app_router.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/app_pump.dart';
import '../helpers/fake_realtime_hub.dart';

void main() {
  testWidgets('inside a campaign with alerts on the connection starts with the campaign name', (
    tester,
  ) async {
    final connection = RecordingBackgroundConnection();
    final hub = FakeRealtimeHub();
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/general',
      realtime: hub,
      overrides: [backgroundConnectionProvider.overrideWithValue(connection)],
    );

    expect(connection.started, ['La Mina Perdida']);
    expect(connection.isRunning, isTrue);
    expect(hub.connects, ['c1']);
  });

  testWidgets('leaving the campaign stops the connection', (tester) async {
    final connection = RecordingBackgroundConnection();
    final router = await pumpRealApp(
      tester,
      location: '/campaigns/c1/general',
      overrides: [backgroundConnectionProvider.overrideWithValue(connection)],
    );
    expect(connection.isRunning, isTrue);

    router.go(AppRoutes.home);
    await tester.pumpAndSettle();

    expect(connection.isRunning, isFalse);
  });

  testWidgets('Disconnect drops the hub and the connection in the app scope', (tester) async {
    final connection = RecordingBackgroundConnection();
    final hub = FakeRealtimeHub();
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/general',
      realtime: hub,
      overrides: [backgroundConnectionProvider.overrideWithValue(connection)],
    );

    connection.pressDisconnect();
    await tester.pump(const Duration(seconds: 1));

    expect(connection.isRunning, isFalse);
    expect(hub.disconnects, 1);
    await tester.pump(const Duration(minutes: 2));
    expect(hub.connects, ['c1']);
  });

  testWidgets('outside a campaign nothing starts', (tester) async {
    final connection = RecordingBackgroundConnection();
    await pumpRealApp(
      tester,
      location: AppRoutes.home,
      fakes: AppFakes(),
      overrides: [backgroundConnectionProvider.overrideWithValue(connection)],
    );

    expect(connection.started, isEmpty);
  });
}
