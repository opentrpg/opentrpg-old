import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaign_shell.dart';

import 'helpers/fake_realtime_hub.dart';
import 'realtime_fixtures.dart';

void main() {
  group('shell connection', () {
    testWidgets('connects when the shell mounts with its campaign and disconnects on exit', (
      tester,
    ) async {
      final (:hub, :router, characters: _, stash: _) = await pumpRealtimeShell(
        tester,
        location: '/campaigns/c1',
      );

      expect(hub.connects, ['c1']);
      expect(hub.disconnects, 0);
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);

      router.go('/');
      await tester.pumpAndSettle();

      expect(find.byType(CampaignShell), findsNothing);
      expect(hub.disconnects, 1);
      expect(hub.campaignId, isNull);
    });

    testWidgets(
      'without network it does not try to connect and says so; connects when the network returns',
      (tester) async {
        final (:hub, characters: _, stash: _, router: _) = await pumpRealtimeShell(
          tester,
          offline: true,
        );

        expect(hub.connects, isEmpty);
        expect(find.byKey(const Key('realtime-offline')), findsOneWidget);
        expect(find.byTooltip('Realtime: no network'), findsOneWidget);

        final container = ProviderScope.containerOf(tester.element(find.byType(CampaignShell)));
        container.read(connectivityProvider.notifier).reportRequestSucceeded();
        await tester.pumpAndSettle();

        expect(hub.connects, ['c1']);
        expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
      },
    );

    testWidgets('the icon reflects the reconnection; only a gap reloads the data', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(tester);
      final reads = characters.reads.length;

      hub.setStatus(RealtimeStatus.reconnecting);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('realtime-reconnecting')), findsOneWidget);
      expect(find.byTooltip('Realtime: reconnecting…'), findsOneWidget);

      hub.setStatus(RealtimeStatus.connected);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
      expect(characters.reads.length, reads);

      hub.emit(const SyncGap(campaignId: 'c1'));
      await tester.pumpAndSettle();
      expect(characters.reads.length, greaterThan(reads));
    });

    testWidgets('a failed HTTP request does not make the icon lie: the hub decides', (
      tester,
    ) async {
      final (:hub, characters: _, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        lastRequestFailed: true,
      );

      expect(hub.connects, ['c1']);
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
      expect(find.byTooltip('Live'), findsOneWidget);
      expect(find.byKey(const Key('connection-banner-reconnecting')), findsNothing);
      expect(find.byKey(const Key('connection-banner-offline')), findsNothing);
    });

    testWidgets(
      'when the hub fails to connect, the amber banner counts down and Retry connects now',
      (tester) async {
        final failing = FakeRealtimeHub(failConnect: true);
        await pumpRealtimeShell(tester, hub: failing);

        expect(failing.connects, ['c1']);
        expect(find.byKey(const Key('connection-banner-reconnecting')), findsOneWidget);
        expect(find.textContaining('Reconnecting… ('), findsOneWidget);

        failing.failConnect = false;
        await tester.tap(find.byKey(const Key('realtime-retry')));
        await tester.pumpAndSettle();

        expect(failing.connects, ['c1', 'c1']);
        expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
        expect(find.byKey(const Key('connection-banner-reconnecting')), findsNothing);
      },
    );

    testWidgets('without network the banner is red and Retry does nothing until it returns', (
      tester,
    ) async {
      final (:hub, characters: _, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        offline: true,
      );

      expect(find.byKey(const Key('connection-banner-offline')), findsOneWidget);
      await tester.tap(find.byKey(const Key('realtime-retry')));
      await tester.pumpAndSettle();
      expect(hub.connects, isEmpty);
    });

    testWidgets('when the connection fails it retries after a while', (tester) async {
      final failing = FakeRealtimeHub(failConnect: true);
      await pumpRealtimeShell(tester, hub: failing);

      expect(failing.connects, ['c1']);
      expect(find.byKey(const Key('realtime-offline')), findsOneWidget);

      failing.failConnect = false;
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(failing.connects, ['c1', 'c1']);
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
    });
  });
}
