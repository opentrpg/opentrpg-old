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

Future<_FixedRealtime> _pump(WidgetTester tester, RealtimeState state) async {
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
          body: const Column(children: [ConnectionBanner(campaignId: 'c1')]),
        ),
      ),
    ),
  );
  await tester.pump();
  return fake;
}

const _band = Key('connection-banner-offline');

Future<void> _goOffline(WidgetTester tester) async {
  final container = ProviderScope.containerOf(tester.element(find.byType(ConnectionBanner)));
  container.read(connectivityProvider.notifier).reportRequestFailed();
  await tester.pump();
}

void main() {
  group('ConnectionBanner', () {
    testWidgets('connected: no band and the icon says "Live"', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.connected));

      expect(find.byKey(_band), findsNothing);
      expect(find.byKey(const Key('realtime-retry')), findsNothing);
      expect(find.byKey(const Key('realtime-connected')), findsOneWidget);
      expect(find.byTooltip('Live'), findsOneWidget);
    });

    for (final state in [
      const RealtimeState(status: RealtimeStatus.connecting),
      const RealtimeState(status: RealtimeStatus.reconnecting),
      RealtimeState(status: RealtimeStatus.disconnected, nextRetryAt: DateTime(2026, 10, 6, 20)),
    ]) {
      testWidgets('${state.status} while writes work: no band, only the grey seal', (tester) async {
        await _pump(tester, state);

        expect(find.byKey(_band), findsNothing);
        expect(find.textContaining('Reconnecting'), findsNothing);
        expect(find.byKey(const Key('realtime-connected')), findsNothing);
      });
    }

    testWidgets('the band is a thin raised surface with muted text and a stripe', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.offline));
      await _goOffline(tester);

      final tokens = tester.element(find.byKey(_band)).tokens;
      final band = tester.widget<Material>(
        find.descendant(of: find.byKey(_band), matching: find.byType(Material)).first,
      );
      expect(band.color, tokens.stoneRaised);
      final text = tester
          .widgetList<RichText>(
            find.descendant(of: find.byKey(_band), matching: find.byType(RichText)),
          )
          .firstWhere((t) => t.text.toPlainText().startsWith('Offline'));
      expect(text.text.style?.color, tokens.boneMuted);
    });

    testWidgets('without network it says read only and Retry tries again', (tester) async {
      final fake = await _pump(tester, const RealtimeState(status: RealtimeStatus.offline));
      await _goOffline(tester);

      expect(find.text('Offline · read only'), findsOneWidget);
      await tester.tap(find.byKey(const Key('realtime-retry')));
      expect(fake.retries, 1);
    });

    testWidgets('after a session end it is read only and reopens the sheet', (tester) async {
      await _pump(tester, const RealtimeState(status: RealtimeStatus.connected));
      final container = ProviderScope.containerOf(tester.element(find.byType(ConnectionBanner)));
      container.read(sessionEndProvider.notifier).end(makeUser());
      await tester.pump();

      expect(find.byKey(_band), findsOneWidget);
      expect(find.text('Offline · read only'), findsOneWidget);

      await tester.tap(find.byKey(const Key('connection-banner-sign-in')));
      expect(container.read(sessionEndProvider)?.prompts, 2);
    });
  });
}
