import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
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
  late int rejections;

  SignalRRealtimeHub hub() => SignalRRealtimeHub(
    endpoint: () => (baseUrl: 'http://192.0.2.10:8080', pinnedFingerprint: null),
    accessToken: () async => tokens.removeAt(0),
    onUnauthorized: () async => renewals++,
    linkFactory: (url, _) {
      if (rejections-- > 0) return _RejectingLink(url, startError);
      return FakeHubLink(url);
    },
  );

  setUp(() {
    tokens = ['access-expired', 'access-renewed'];
    renewals = 0;
    rejections = 99;
  });

  test('a 401 from the hub renews the session and tries once more with the new token', () async {
    startError = HttpError('Unauthorized', 401);
    final realtime = hub();
    addTearDown(realtime.dispose);

    await expectLater(realtime.connect('c1'), throwsA(isA<HttpError>()));

    expect(renewals, 1);
    expect(tokens, isEmpty);
    expect(realtime.status, RealtimeStatus.disconnected);
  });

  test('a 401 followed by a good start connects without reporting a disconnection', () async {
    startError = HttpError('Unauthorized', 401);
    rejections = 1;
    final realtime = hub();
    addTearDown(realtime.dispose);
    final statuses = <RealtimeStatus>[];
    realtime.statusChanges.listen(statuses.add);

    await realtime.connect('c1');
    await Future<void>.delayed(Duration.zero);

    expect(renewals, 1);
    expect(tokens, isEmpty);
    expect(realtime.status, RealtimeStatus.connected);
    expect(statuses, [RealtimeStatus.connecting, RealtimeStatus.connected]);
  });

  test('a network failure does not renew', () async {
    startError = Exception('connection refused');
    final realtime = hub();
    addTearDown(realtime.dispose);

    await expectLater(realtime.connect('c1'), throwsA(isA<Exception>()));

    expect(renewals, 0);
    expect(tokens, ['access-renewed']);
  });
}
