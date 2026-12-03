import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/server/ui/server_live_connection.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import 'helpers/fake_realtime_hub.dart';

Future<ProviderContainer> _pump(WidgetTester tester, FakeRealtimeHub hub) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeRealtimeOverride(hub)],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: coreLocalizationsDelegates,
        supportedLocales: CoreLocalizations.supportedLocales,
        home: Scaffold(
          body: ServerLiveConnection(now: () => DateTime.now().add(const Duration(minutes: 5))),
        ),
      ),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(ServerLiveConnection)));
}

void main() {
  testWidgets('the Server screen follows the live connection of the hub', (tester) async {
    final hub = FakeRealtimeHub();
    final container = await _pump(tester, hub);

    expect(find.textContaining(RegExp('live connection', caseSensitive: false)), findsOneWidget);
    expect(find.text('It connects when you open a campaign'), findsOneWidget);
    expect(find.byKey(const Key('server-live-last')), findsNothing);

    await hub.connect('c1');
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('server-live-connected')), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.byKey(const Key('server-live-last')), findsNothing);

    hub.setStatus(RealtimeStatus.reconnecting);
    await tester.pump();
    await tester.pump();
    expect(find.text('Reconnecting…'), findsOneWidget);
    expect(find.text('Last connected 5 min ago'), findsOneWidget);

    hub.setStatus(RealtimeStatus.disconnected);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('server-live-offline')), findsOneWidget);

    container.read(connectivityProvider.notifier).reportRequestFailed();
    hub.setStatus(RealtimeStatus.connected);
    await tester.pump();
    await tester.pump();
    expect(find.text('Connected'), findsOneWidget);
  });
}
