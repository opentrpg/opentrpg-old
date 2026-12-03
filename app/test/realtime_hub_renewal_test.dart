import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';
import 'package:signalr_netcore/errors.dart';

import 'helpers/network_change_helpers.dart';

class _RejectingLink extends FakeHubLink {
  _RejectingLink(super.url, this.error);

  final Object error;

  @override
  Future<void> start() async {
    starts++;
    throw error;
  }
}

void main() {
  late List<String> tokens;
  late int renewals;
  late Object startError;

  SignalRRealtimeHub hub() => SignalRRealtimeHub(
    endpoint: () => (baseUrl: 'http://192.0.2.10:8080', pinnedFingerprint: null),
    accessToken: () async => tokens.removeAt(0),
    onUnauthorized: () async => renewals++,
    linkFactory: (url, _) => _RejectingLink(url, startError),
  );

  setUp(() {
    tokens = ['access-expired', 'access-renewed'];
    renewals = 0;
  });

  test('a 401 from the hub renews the session before the next attempt', () async {
    startError = HttpError('Unauthorized', 401);
    final realtime = hub();
    addTearDown(realtime.dispose);

    await expectLater(realtime.connect('c1'), throwsA(isA<HttpError>()));

    expect(renewals, 1);
    expect(tokens, ['access-renewed']);
  });

  test('a network failure does not renew', () async {
    startError = Exception('connection refused');
    final realtime = hub();
    addTearDown(realtime.dispose);

    await expectLater(realtime.connect('c1'), throwsA(isA<Exception>()));

    expect(renewals, 0);
  });
}
