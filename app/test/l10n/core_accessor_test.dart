import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/connection_banner.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/realtime_status_icon.dart';
import 'package:opentrpg_core/features/compendium/ui/compendium_page.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

class _Reconnecting extends CampaignRealtime {
  _Reconnecting() : super('c1');

  @override
  RealtimeState build() => const RealtimeState(status: RealtimeStatus.reconnecting);
}

Widget _bare(Widget home) => ProviderScope(
  overrides: [campaignRealtimeProvider('c1').overrideWith(_Reconnecting.new)],
  child: MaterialApp(home: home),
);

void main() {
  testWidgets('core widgets build in a bare MaterialApp, in English', (tester) async {
    await tester.pumpWidget(
      _bare(
        Scaffold(
          appBar: AppBar(actions: const [RealtimeStatusIcon(campaignId: 'c1')]),
          body: const Column(children: [ConnectionBanner(campaignId: 'c1')]),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Realtime: reconnecting…'), findsOneWidget);
    expect(find.textContaining('Reconnecting…'), findsOneWidget);
  });

  testWidgets('the compendium builds in a bare MaterialApp', (tester) async {
    await tester.pumpWidget(_bare(const CompendiumPage()));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(CompendiumPage), findsOneWidget);
  });

  testWidgets('the accessor follows the active locale without a delegate', (tester) async {
    late CoreLocalizations strings;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('es'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Builder(
          builder: (context) {
            strings = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(strings.loginSubmit, 'Entrar');
  });
}
