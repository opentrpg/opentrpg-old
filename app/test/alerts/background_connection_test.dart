import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/session_end.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/foreground_service_connection.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/features/campaigns/data/campaign_background.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';

import '../helpers/alert_fakes.dart';
import '../helpers/fake_realtime_hub.dart';
import '../helpers/fakes.dart';
import '../helpers/network_change_helpers.dart';

class _Auth extends AuthController {
  @override
  AuthState build() => AuthSignedIn(makeUser());

  void signOut() => state = const AuthSignedOut();
}

typedef _Setup = ({
  ProviderContainer container,
  RecordingBackgroundConnection connection,
  FakeRealtimeHub hub,
});

Future<_Setup> _setUp(WidgetTester tester, {bool alerts = true}) async {
  final connection = RecordingBackgroundConnection();
  final hub = FakeRealtimeHub();
  final container = ProviderContainer(
    overrides: [
      connectivitySourceProvider.overrideWithValue(NetworkSource()),
      authControllerProvider.overrideWith(_Auth.new),
      realtimeHubProvider.overrideWithValue(hub),
      campaignsRepositoryProvider.overrideWithValue(
        FakeCampaignsRepository(campaigns: [makeCampaign()]),
      ),
      backgroundConnectionProvider.overrideWithValue(connection),
    ],
  );
  addTearDown(container.dispose);
  if (!alerts) container.read(alertSettingsProvider.notifier).setEnabled(false);
  container
    ..listen(campaignRealtimeProvider('c1'), (_, _) {})
    ..listen(campaignBackgroundProvider('c1'), (_, _) {});
  await container.read(campaignDetailControllerProvider('c1').future);
  await tester.pump();
  await tester.pump();
  container.read(campaignBackgroundProvider('c1'));
  return (container: container, connection: connection, hub: hub);
}

Future<void> _resume(WidgetTester tester, ProviderContainer container) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  container
    ..read(campaignRealtimeProvider('c1'))
    ..read(campaignBackgroundProvider('c1'));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('with alerts on the connection starts for the open campaign', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);

    expect(connection.started, ['La Mina Perdida']);
    expect(connection.isRunning, isTrue);
    expect(hub.connects, ['c1']);
  });

  testWidgets('with alerts off the connection does not start', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester, alerts: false);

    expect(connection.started, isEmpty);
    expect(hub.connects, ['c1']);
  });

  testWidgets('turning alerts off stops the connection', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);

    container.read(alertSettingsProvider.notifier).setEnabled(false);
    await tester.pump();

    expect(connection.isRunning, isFalse);
  });

  testWidgets('signing out stops the connection', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);

    (container.read(authControllerProvider.notifier) as _Auth).signOut();
    await tester.pump();

    expect(connection.isRunning, isFalse);
  });

  testWidgets('Disconnect stops the connection and the hub until the app resumes', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);

    connection.pressDisconnect();
    await tester.pump();
    await tester.pump(const Duration(minutes: 2));

    expect(connection.isRunning, isFalse);
    expect(hub.disconnects, 1);
    expect(hub.connects, ['c1']);
    expect(container.read(campaignRealtimeProvider('c1')).status, RealtimeStatus.offline);

    await _resume(tester, container);

    expect(hub.connects, ['c1', 'c1']);
    expect(connection.started, ['La Mina Perdida', 'La Mina Perdida']);
    expect(connection.isRunning, isTrue);
  });

  testWidgets('a closed game session keeps the connection 30 minutes more', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);
    final table = container.read(campaignTableOpenProvider('c1').notifier)..sessionClosed();

    await tester.pump(const Duration(minutes: 29));
    expect(connection.isRunning, isTrue);
    await tester.pump(const Duration(minutes: 2));
    container.read(campaignBackgroundProvider('c1'));
    expect(connection.isRunning, isFalse);

    table.sessionStarted();
    container.read(campaignBackgroundProvider('c1'));
    await tester.pump();
    expect(connection.started, hasLength(2));
  });

  testWidgets('an ended sign-in stops the connection', (tester) async {
    final (:container, :connection, :hub) = await _setUp(tester);

    container.read(sessionEndProvider.notifier).end(makeUser());
    container.read(campaignBackgroundProvider('c1'));
    await tester.pump();

    expect(connection.isRunning, isFalse);
  });

  test('the default connection does nothing', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final connection = container.read(backgroundConnectionProvider);

    await connection.start('La Mina Perdida');

    expect(connection, isA<NoopBackgroundConnection>());
    expect(connection.isRunning, isFalse);
    expect(ForegroundServiceConnection.create(), isA<NoopBackgroundConnection>());
  });
}
