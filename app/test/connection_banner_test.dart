import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/session_end.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/connection_banner.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/realtime_status_icon.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import 'helpers/fakes.dart';

class _FixedRealtime extends CampaignRealtime {
  _FixedRealtime(this.initial) : super('c1');

  final RealtimeState initial;
  int retries = 0;

  @override
  RealtimeState build() => initial;

  @override
  Future<void> retryNow() async => retries++;
}

final _t0 = DateTime(2026, 10, 6, 20);

Future<_FixedRealtime> _pump(
  WidgetTester tester,
  RealtimeState state, {
  DateTime Function()? now,
}) async {
  final fake = _FixedRealtime(state);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [campaignRealtimeProvider('c1').overrideWith(() => fake)],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: coreLocalizationsDelegates,
        supportedLocales: CoreLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(actions: const [RealtimeStatusIcon(campaignId: 'c1')]),
          body: Column(
            children: [ConnectionBanner(campaignId: 'c1', now: now ?? () => _t0)],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return fake;
}

const _amber = Key('connection-banner-reconnecting');
const _red = Key('connection-banner-offline');

void main() {
  group('ConnectionBanner', () {
    testWidgets('connected: no strip and the gold icon says "Live"', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.connected));

      expect(find.byKey(_amber), findsNothing);
      expect(find.byKey(_red), findsNothing);
      expect(find.byKey(const Key('realtime-retry')), findsNothing);
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
      expect(find.byTooltip('Live'), findsOneWidget);
    });

    for (final status in [RealtimeStatus.connecting, RealtimeStatus.reconnecting]) {
      testWidgets('$status: amber "Reconnecting…" strip and grey icon', (tester) async {
        await _pump(tester, RealtimeState(status: status));

        expect(find.byKey(_amber), findsOneWidget);
        expect(find.text('Reconnecting…'), findsOneWidget);
        expect(find.byKey(_red), findsNothing);
        expect(find.byKey(const Key('realtime-reconnecting')), findsOneWidget);
        expect(find.byKey(const Key('realtime-connected')), findsNothing);
      });
    }

    testWidgets('disconnected with a scheduled retry: amber with a countdown', (tester) async {
      var now = _t0;
      final fake = await _pump(
        tester,
        RealtimeState(
          status: RealtimeStatus.disconnected,
          nextRetryAt: _t0.add(const Duration(seconds: 5)),
        ),
        now: () => now,
      );

      expect(find.byKey(_amber), findsOneWidget);
      expect(find.text('Reconnecting… (5 s)'), findsOneWidget);

      now = _t0.add(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Reconnecting… (3 s)'), findsOneWidget);

      now = _t0.add(const Duration(seconds: 9));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Reconnecting… (0 s)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('realtime-retry')));
      expect(fake.retries, 1);
    });

    testWidgets('disconnected without a retry: red with the age of the data and Retry', (
      tester,
    ) async {
      final fake = await _pump(
        tester,
        RealtimeState(
          status: RealtimeStatus.disconnected,
          lastConnectedAt: _t0.subtract(const Duration(minutes: 5)),
        ),
      );

      expect(find.byKey(_red), findsOneWidget);
      expect(find.byKey(_amber), findsNothing);
      expect(find.text('No live connection · data from 5 min ago'), findsOneWidget);
      expect(find.byKey(const Key('realtime-offline')), findsOneWidget);

      await tester.tap(find.byKey(const Key('realtime-retry')));
      expect(fake.retries, 1);
    });

    testWidgets('offline: red; without previous data it does not invent an age', (tester) async {
      final fake = await _pump(tester, const RealtimeState(status: RealtimeStatus.offline));

      expect(find.byKey(_red), findsOneWidget);
      expect(find.text('No live connection'), findsOneWidget);
      expect(find.byTooltip('Realtime: no network'), findsOneWidget);

      await tester.tap(find.byKey(const Key('realtime-retry')));
      expect(fake.retries, 1);
    });

    testWidgets('the band is a thin raised surface with muted text and a stripe', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.reconnecting));

      final tokens = tester.element(find.byKey(_amber)).tokens;
      final band = tester.widget<Material>(
        find.descendant(of: find.byKey(_amber), matching: find.byType(Material)).first,
      );
      expect(band.color, tokens.stoneRaised);
      final text = tester
          .widgetList<RichText>(
            find.descendant(of: find.byKey(_amber), matching: find.byType(RichText)),
          )
          .firstWhere((t) => t.text.toPlainText().startsWith('Reconnecting'));
      expect(text.text.style?.color, tokens.boneMuted);
    });

    testWidgets('without network it says read only', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.offline));
      final container = ProviderScope.containerOf(tester.element(find.byType(ConnectionBanner)));
      container.read(connectivityProvider.notifier).reportRequestFailed();
      await tester.pump();

      expect(find.text('Offline · read only'), findsOneWidget);
      expect(find.byKey(const Key('realtime-retry')), findsOneWidget);
    });

    testWidgets('after a session end it is read only and reopens the sheet', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.offline));
      final container = ProviderScope.containerOf(tester.element(find.byType(ConnectionBanner)));
      container.read(sessionEndProvider.notifier).end(makeUser());
      await tester.pump();

      expect(find.byKey(_red), findsOneWidget);
      expect(find.text('Offline · read only'), findsOneWidget);
      expect(find.text('Reconnecting…'), findsNothing);

      await tester.tap(find.byKey(const Key('connection-banner-sign-in')));
      expect(container.read(sessionEndProvider)?.prompts, 2);
    });
  });
}
