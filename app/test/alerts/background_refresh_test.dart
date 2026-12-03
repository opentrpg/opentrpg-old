import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/features/maps/data/maps_controllers.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import '../helpers/content_fakes.dart';
import '../helpers/fake_realtime_hub.dart';
import '../helpers/fakes.dart';
import '../helpers/network_change_helpers.dart';

void main() {
  late bool foreground;
  late FakeMapsRepository maps;
  late FakeRealtimeHub hub;
  late ProviderContainer container;

  Future<void> setUpMaps(WidgetTester tester) async {
    foreground = true;
    maps = FakeMapsRepository(maps: [makeMap()]);
    hub = FakeRealtimeHub();
    container = ProviderContainer(
      overrides: [
        connectivitySourceProvider.overrideWithValue(NetworkSource()),
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        realtimeHubProvider.overrideWithValue(hub),
        mapsRepositoryProvider.overrideWithValue(maps),
        appInForegroundProvider.overrideWithValue(() => foreground),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(campaignRealtimeProvider('c1'), (_, _) {})
      ..listen(mapDetailControllerProvider('m1'), (_, _) {});
    await container.read(mapDetailControllerProvider('m1').future);
    await tester.pump();
  }

  Future<int> requests(WidgetTester tester) async {
    await tester.pump();
    await container.read(mapDetailControllerProvider('m1').future);
    return maps.requested.length;
  }

  testWidgets('in the foreground a map event refetches the map at once', (tester) async {
    await setUpMaps(tester);

    hub.emitJson({'type': 'map.updated', 'campaignId': 'c1', 'entityId': 'm1'});

    expect(await requests(tester), 2);
  });

  testWidgets('in the background map events wait for the app to resume', (tester) async {
    await setUpMaps(tester);
    foreground = false;

    hub.emitJson({'type': 'map.updated', 'campaignId': 'c1', 'entityId': 'm1'});
    hub.emitJson({'type': 'map.fog.updated', 'campaignId': 'c1', 'entityId': 'm1'});
    expect(await requests(tester), 1);

    foreground = true;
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

    expect(await requests(tester), 2);
  });
}
