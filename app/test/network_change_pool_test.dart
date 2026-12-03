import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'helpers/connection_diagnostics_helpers.dart';
import 'helpers/fakes.dart';
import 'helpers/network_change_helpers.dart';

void main() {
  group('pool HTTP', () {
    test('resetConnections cierra el adaptador a la fuerza y crea otro', () {
      final adapters = <RecordingAdapter>[];
      final client = ApiClient(
        baseUrl: 'https://trpg.example.com',
        adapterFactory: () {
          final adapter = RecordingAdapter();
          adapters.add(adapter);
          return adapter;
        },
      );
      expect(adapters, hasLength(1));
      expect(client.dio.httpClientAdapter, same(adapters[0]));

      client.resetConnections();

      expect(adapters, hasLength(2));
      expect(adapters[0].closedWithForce, isTrue);
      expect(client.dio.httpClientAdapter, same(adapters[1]));
      expect(adapters[1].closedWithForce, isNull);
    });

    testWidgets('el cliente de la app renueva su pool en cada cambio de red', (tester) async {
      final source = NetworkSource();
      final container = ProviderContainer(
        overrides: [
          connectivitySourceProvider.overrideWithValue(source),
          fakeServerConfigOverride(),
        ],
      );
      addTearDown(container.dispose);
      container.listen(connectivityProvider, (_, _) {});
      final client = container.read(apiClientProvider);
      await tester.pump();
      final first = client.dio.httpClientAdapter;

      source.controller.add(netWifi);
      await tester.pump();
      expect(client.dio.httpClientAdapter, same(first));

      source.controller.add(netMobile);
      await tester.pump();
      expect(client.dio.httpClientAdapter, isNot(same(first)));
      await expectLater(
        first.fetch(RequestOptions(path: 'https://trpg.example.com/health'), null, null),
        throwsA(isA<StateError>()),
      );
      await source.controller.close();
    });
  });

  group('diagnóstico de red', () {
    late CoreLocalizations l10n;

    setUpAll(() async => l10n = await loadEnglish());

    test('muestra la red y la resolución y avisa de una IP privada con datos móviles', () {
      const home = NetworkReport(
        network: netWifi,
        host: 'trpg.example.com',
        addresses: ['192.168.1.20'],
      );
      expect(home.networkLine(l10n), 'Current network: Wi-Fi');
      expect(home.resolutionLine(l10n), 'trpg.example.com → 192.168.1.20');
      expect(home.hint(l10n), isNull);

      const outside = NetworkReport(
        network: netMobile,
        host: 'trpg.example.com',
        addresses: ['192.168.1.20'],
      );
      expect(outside.networkLine(l10n), 'Current network: mobile data');
      expect(outside.hint(l10n), contains('private IP'));

      const public = NetworkReport(
        network: netMobile,
        host: 'trpg.example.com',
        addresses: ['203.0.113.7'],
      );
      expect(public.hint(l10n), isNull);

      const failed = NetworkReport(network: netMobile, host: 'trpg.example.com', error: 'sin DNS');
      expect(failed.resolutionLine(l10n), 'trpg.example.com → could not resolve (sin DNS)');
    });
  });
}
