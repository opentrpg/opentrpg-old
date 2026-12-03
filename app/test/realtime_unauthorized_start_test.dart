import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/connection_banner.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/realtime_status_icon.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/server/ui/server_live_connection.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:signalr_netcore/errors.dart';

import 'helpers/fakes.dart';
import 'helpers/network_change_helpers.dart';

class _UnauthorizedLink extends FakeHubLink {
  _UnauthorizedLink(super.url);

  @override
  Future<void> start() async {
    starts++;
    throw HttpError('Unauthorized', 401);
  }
}

Future<(ProviderContainer, NetworkSource)> _pump(WidgetTester tester, {int rejections = 1}) async {
  final source = NetworkSource();
  var rejected = 0;
  final hub = SignalRRealtimeHub(
    endpoint: () => (baseUrl: 'https://trpg.example.com', pinnedFingerprint: null),
    accessToken: () async => 'token',
    onUnauthorized: () => Future<void>.delayed(const Duration(milliseconds: 800)),
    linkFactory: (url, _) => rejected++ < rejections ? _UnauthorizedLink(url) : FakeHubLink(url),
  );
  final container = ProviderContainer(
    overrides: [
      connectivitySourceProvider.overrideWithValue(source),
      authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
      realtimeHubProvider.overrideWithValue(hub),
    ],
  );
  container.listen(campaignRealtimeProvider('c1'), (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: coreLocalizationsDelegates,
        supportedLocales: CoreLocalizations.supportedLocales,
        home: const Scaffold(
          appBar: _Bar(),
          body: Column(
            children: [
              ConnectionBanner(campaignId: 'c1'),
              ServerLiveConnection(),
            ],
          ),
        ),
      ),
    ),
  );
  return (container, source);
}

class _Bar extends StatelessWidget implements PreferredSizeWidget {
  const _Bar();

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) =>
      AppBar(actions: const [RealtimeStatusIcon(campaignId: 'c1')]);
}

void _expectLive(WidgetTester tester, ProviderContainer container) {
  expect(container.read(campaignRealtimeProvider('c1')).status, RealtimeStatus.connected);
  expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
  expect(find.byKey(const Key('connection-banner-offline')), findsNothing);
  expect(find.byType(StripeBand), findsNothing);
  expect(find.byKey(const Key('server-live-connected')), findsOneWidget);
}

void main() {
  testWidgets('a 401 at start renews the session and connects without a band', (tester) async {
    final (container, source) = await _pump(tester);

    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const Key('connection-banner-offline')), findsNothing);
      expect(find.byType(StripeBand), findsNothing);
    }
    await tester.pump(const Duration(seconds: 1));

    _expectLive(tester, container);
    container.dispose();
    await tester.pump(const Duration(minutes: 1));
    await source.controller.close();
  });

  testWidgets('a network change while the 401 is renewed does not leave the state behind', (
    tester,
  ) async {
    final (container, source) = await _pump(tester);

    source.controller.add(netMobile);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    _expectLive(tester, container);
    container.dispose();
    await tester.pump(const Duration(minutes: 1));
    await source.controller.close();
  });
}
