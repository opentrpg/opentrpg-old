import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';

import 'helpers/network_change_helpers.dart';

void main() {
  group('SignalRRealtimeHub on network changes', () {
    testWidgets('switching from Wi-Fi to mobile data reconnects with a new connection', (
      tester,
    ) async {
      final setup = await setUpNetwork(tester);
      final links = setup.links.created;
      expect(links, hasLength(1));
      expect(links[0].invocations, ['JoinCampaign c1,null']);
      expect(links[0].hasEventHandler, isTrue);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);

      setup.source.controller.add(netMobile);
      await tester.pump();
      await tester.pump();

      expect(links, hasLength(2));
      expect(links[0].stops, 1);
      expect(links[1].starts, 1);
      expect(links[1].invocations, ['JoinCampaign c1,null']);
      expect(setup.hub.status, RealtimeStatus.connected);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(realtimeOf(setup).nextRetryAt, isNull);
      await tearDownNetwork(tester, setup);
    });

    testWidgets('a hung start does not block the next connection', (tester) async {
      final setup = await setUpNetwork(tester, hang: {0});
      final links = setup.links.created;
      expect(links, hasLength(1));
      expect(realtimeOf(setup).status, RealtimeStatus.connecting);

      setup.source.controller.add(netMobile);
      await tester.pump();
      await tester.pump();

      expect(links, hasLength(2));
      expect(links[0].stops, 1);
      expect(links[1].invocations, ['JoinCampaign c1,null']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);

      await tester.pump(const Duration(seconds: 20));
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(realtimeOf(setup).nextRetryAt, isNull);
      expect(links, hasLength(2));
      await tearDownNetwork(tester, setup);
    });

    testWidgets(
      'if start does not finish in 15 s it marks it disconnected and retries with another',
      (tester) async {
        final setup = await setUpNetwork(tester, hang: {0});
        final links = setup.links.created;

        await tester.pump(const Duration(seconds: 15));
        expect(links[0].stops, 1);
        expect(realtimeOf(setup).status, RealtimeStatus.disconnected);
        expect(realtimeOf(setup).nextRetryAt, isNotNull);

        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
        expect(links, hasLength(2));
        expect(realtimeOf(setup).status, RealtimeStatus.connected);
        await tearDownNetwork(tester, setup);
      },
    );

    testWidgets('when automatic reconnection runs out the own retry takes over', (tester) async {
      final setup = await setUpNetwork(tester);
      final links = setup.links.created;

      links[0].drop();
      await tester.pump();
      expect(realtimeOf(setup).status, RealtimeStatus.reconnecting);

      links[0].giveUp();
      await tester.pump();
      expect(realtimeOf(setup).status, RealtimeStatus.disconnected);
      expect(realtimeOf(setup).nextRetryAt, isNotNull);

      await tester.pump(CampaignRealtime.retryDelays.first);
      await tester.pump();
      expect(links, hasLength(2));
      expect(links[1].invocations, ['JoinCampaign c1,null']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      await tearDownNetwork(tester, setup);
    });

    testWidgets('does not stay forever in "Reconnecting"', (tester) async {
      final setup = await setUpNetwork(tester);
      final links = setup.links.created;

      links[0].drop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 44));
      expect(realtimeOf(setup).status, RealtimeStatus.reconnecting);

      await tester.pump(const Duration(seconds: 1));
      expect(links[0].stops, 1);
      expect(realtimeOf(setup).status, RealtimeStatus.disconnected);
      expect(realtimeOf(setup).nextRetryAt, isNotNull);

      await tester.pump(CampaignRealtime.retryDelays.first);
      await tester.pump();
      expect(links, hasLength(2));
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      await tearDownNetwork(tester, setup);
    });

    testWidgets('if automatic reconnection works it rejoins the campaign', (tester) async {
      final setup = await setUpNetwork(tester);
      final link = setup.links.created.single;

      link.drop();
      await tester.pump();
      link.reconnected();
      await tester.pump();
      await tester.pump();

      expect(link.invocations, ['JoinCampaign c1,null', 'JoinCampaign c1,null']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      await tester.pump(const Duration(minutes: 1));
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(setup.links.created, hasLength(1));
      await tearDownNetwork(tester, setup);
    });

    test('the client timings fit the server ones', () {
      const serverClientTimeout = Duration(seconds: 60);
      const serverKeepAlive = Duration(seconds: 15);
      expect(serverClientTimeout >= SignalRRealtimeHub.keepAliveInterval * 2, isTrue);
      expect(SignalRRealtimeHub.serverTimeout >= serverKeepAlive * 2, isTrue);
      expect(SignalRRealtimeHub.reconnectDelays, isNotEmpty);
    });
  });
}
