import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';

import 'helpers/network_change_helpers.dart';

void main() {
  group('SignalRRealtimeHub ante cambios de red', () {
    testWidgets('pasar de Wi-Fi a datos móviles reconecta con una conexión nueva', (tester) async {
      final setup = await setUpNetwork(tester);
      final links = setup.links.created;
      expect(links, hasLength(1));
      expect(links[0].invocations, ['JoinCampaign c1']);
      expect(links[0].hasEventHandler, isTrue);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);

      setup.source.controller.add(netMobile);
      await tester.pump();
      await tester.pump();

      expect(links, hasLength(2));
      expect(links[0].stops, 1);
      expect(links[1].starts, 1);
      expect(links[1].invocations, ['JoinCampaign c1']);
      expect(setup.hub.status, RealtimeStatus.connected);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(realtimeOf(setup).nextRetryAt, isNull);
      await tearDownNetwork(tester, setup);
    });

    testWidgets('un start colgado no bloquea la conexión siguiente', (tester) async {
      final setup = await setUpNetwork(tester, hang: {0});
      final links = setup.links.created;
      expect(links, hasLength(1));
      expect(realtimeOf(setup).status, RealtimeStatus.connecting);

      setup.source.controller.add(netMobile);
      await tester.pump();
      await tester.pump();

      expect(links, hasLength(2));
      expect(links[0].stops, 1);
      expect(links[1].invocations, ['JoinCampaign c1']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);

      await tester.pump(const Duration(seconds: 20));
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(realtimeOf(setup).nextRetryAt, isNull);
      expect(links, hasLength(2));
      await tearDownNetwork(tester, setup);
    });

    testWidgets('si start no termina en 15 s la marca desconectada y reintenta con otra', (
      tester,
    ) async {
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
    });

    testWidgets('al agotarse la reconexión automática entra el reintento propio', (tester) async {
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
      expect(links[1].invocations, ['JoinCampaign c1']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      await tearDownNetwork(tester, setup);
    });

    testWidgets('no se queda para siempre en "Reconectando"', (tester) async {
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

    testWidgets('si la reconexión automática funciona vuelve a unirse a la campaña', (
      tester,
    ) async {
      final setup = await setUpNetwork(tester);
      final link = setup.links.created.single;

      link.drop();
      await tester.pump();
      link.reconnected();
      await tester.pump();
      await tester.pump();

      expect(link.invocations, ['JoinCampaign c1', 'JoinCampaign c1']);
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      await tester.pump(const Duration(minutes: 1));
      expect(realtimeOf(setup).status, RealtimeStatus.connected);
      expect(setup.links.created, hasLength(1));
      await tearDownNetwork(tester, setup);
    });

    test('los tiempos del cliente encajan con los del servidor', () {
      const serverClientTimeout = Duration(seconds: 60);
      const serverKeepAlive = Duration(seconds: 15);
      expect(serverClientTimeout >= SignalRRealtimeHub.keepAliveInterval * 2, isTrue);
      expect(SignalRRealtimeHub.serverTimeout >= serverKeepAlive * 2, isTrue);
      expect(SignalRRealtimeHub.reconnectDelays, isNotEmpty);
    });
  });
}
