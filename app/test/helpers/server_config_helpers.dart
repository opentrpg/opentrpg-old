import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/server/server_config_repository.dart';
import 'package:opentrpg_core/core/server/server_probe.dart';

import 'fakes.dart';

const fingerprint = 'AB:CD:EF:01:23:45:67:89';

Future<FakeServerProbe> pumpServerApp(
  WidgetTester tester, {
  required FakeServerConfigRepository config,
  FakeServerProbe? probe,
  FakeTokenStorage? storage,
}) async {
  final fakeProbe =
      probe ??
      FakeServerProbe(
        result: const ServerProbeResult(name: 'Taberna', version: '1.2.3'),
      );
  final tokens = storage ?? FakeTokenStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        serverConfigRepositoryProvider.overrideWithValue(config),
        serverProbeProvider.overrideWithValue(fakeProbe),
        tokenStorageProvider.overrideWithValue(tokens),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository(storage: tokens)),
        fakeServerInfoOverride,
        fakeCampaignsOverride,
      ],
      child: const OpenTrpgApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fakeProbe;
}
