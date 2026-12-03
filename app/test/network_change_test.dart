import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';

import 'helpers/network_change_helpers.dart';

void main() {
  group('ConnectivityController', () {
    testWidgets('counts every change of the interface set, not only connected/disconnected', (
      tester,
    ) async {
      final source = NetworkSource();
      final container = ProviderContainer(
        overrides: [connectivitySourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(connectivityProvider, (_, _) {});
      await tester.pump();

      ConnectivityStatus status() => container.read(connectivityProvider);
      expect(status().network, netWifi);
      expect(status().networkGeneration, 0);

      source.controller.add(netWifi);
      await tester.pump();
      expect(status().networkGeneration, 0);

      source.controller.add(netMobile);
      await tester.pump();
      expect(status().hasNetwork, isTrue);
      expect(status().network, netMobile);
      expect(status().networkGeneration, 1);

      source.controller.add(const NetworkInterfaces.none());
      await tester.pump();
      expect(status().hasNetwork, isFalse);
      expect(status().networkGeneration, 2);

      container.read(connectivityProvider.notifier).reportRequestSucceeded();
      expect(status().hasNetwork, isTrue);
      expect(status().networkGeneration, 2);
      await source.controller.close();
    });

    testWidgets('returning after more than 30 s in the background counts as a network change', (
      tester,
    ) async {
      var now = DateTime(2026, 10, 7, 20);
      final watcher = AppResumeWatcher(clock: () => now);
      final container = ProviderContainer(
        overrides: [
          appResumedAfterBackgroundProvider.overrideWithValue(watcher.resumedAfterBackground),
        ],
      );
      addTearDown(container.dispose);
      container.listen(connectivityProvider, (_, _) {});
      await tester.pump();

      watcher.onHidden();
      now = now.add(const Duration(seconds: 10));
      watcher.onResumed();
      await tester.pump();
      expect(container.read(connectivityProvider).networkGeneration, 0);

      watcher.onHidden();
      now = now.add(const Duration(seconds: 31));
      watcher.onResumed();
      await tester.pump();
      expect(container.read(connectivityProvider).networkGeneration, 1);
      watcher.dispose();
    });
  });
}
