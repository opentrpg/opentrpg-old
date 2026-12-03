import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/core/realtime/signalr_realtime_hub.dart';
import 'package:signalr_netcore/signalr_client.dart';

import 'fakes.dart';

const netWifi = NetworkInterfaces({NetworkKind.wifi});
const netMobile = NetworkInterfaces({NetworkKind.mobile});

class NetworkSource implements ConnectivitySource {
  final controller = StreamController<NetworkInterfaces>.broadcast();

  @override
  Future<NetworkInterfaces> current() async => netWifi;

  @override
  Stream<NetworkInterfaces> get changes => controller.stream;
}

class FakeHubLink implements HubLink {
  FakeHubLink(this.url, {this.hangStart = false, this.hangStop = false});

  final String url;

  final bool hangStart;

  final bool hangStop;

  @override
  HubConnectionState? state = HubConnectionState.Disconnected;

  int starts = 0;
  int stops = 0;
  final List<String> invocations = [];
  Object? joinResult;

  void Function(List<Object?>?)? _onEvent;
  void Function()? _onReconnecting;
  void Function()? _onReconnected;
  void Function()? _onClose;

  @override
  Future<void> start() async {
    starts++;
    state = HubConnectionState.Connecting;
    if (hangStart) await Completer<void>().future;
    state = HubConnectionState.Connected;
  }

  @override
  Future<void> stop() {
    stops++;
    if (hangStop) return Completer<void>().future;
    state = HubConnectionState.Disconnected;
    return Future.value();
  }

  @override
  Future<Object?> invoke(String method, List<Object?> args) async {
    invocations.add('$method ${args.join(',')}');
    return method == 'JoinCampaign' ? joinResult : null;
  }

  @override
  void onEvent(void Function(List<Object?>? arguments) handler) => _onEvent = handler;

  @override
  void onReconnecting(void Function() handler) => _onReconnecting = handler;

  @override
  void onReconnected(void Function() handler) => _onReconnected = handler;

  @override
  void onClose(void Function() handler) => _onClose = handler;

  void drop() {
    state = HubConnectionState.Reconnecting;
    _onReconnecting?.call();
  }

  void giveUp() {
    state = HubConnectionState.Disconnected;
    _onClose?.call();
  }

  void reconnected() {
    state = HubConnectionState.Connected;
    _onReconnected?.call();
  }

  bool get hasEventHandler => _onEvent != null;

  void emit(Map<String, Object?> json) => _onEvent?.call([json]);
}

class FakeHubLinks {
  FakeHubLinks({this.hang = const {}});

  final Set<int> hang;
  final List<FakeHubLink> created = [];

  HubLink call(String url, Future<String> Function() accessToken) {
    final hangs = hang.contains(created.length);
    final link = FakeHubLink(url, hangStart: hangs, hangStop: hangs);
    created.add(link);
    return link;
  }
}

typedef NetworkSetup = ({
  ProviderContainer container,
  NetworkSource source,
  FakeHubLinks links,
  SignalRRealtimeHub hub,
});

Future<NetworkSetup> setUpNetwork(WidgetTester tester, {Set<int> hang = const {}}) async {
  final source = NetworkSource();
  final links = FakeHubLinks(hang: hang);
  final hub = SignalRRealtimeHub(
    endpoint: () => (baseUrl: 'https://trpg.example.com', pinnedFingerprint: null),
    accessToken: () async => 'token',
    linkFactory: links.call,
  );
  final container = ProviderContainer(
    overrides: [
      connectivitySourceProvider.overrideWithValue(source),
      authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
      realtimeHubProvider.overrideWithValue(hub),
    ],
  );
  container.listen(campaignRealtimeProvider('c1'), (_, _) {});
  await tester.pump();
  await tester.pump();
  return (container: container, source: source, links: links, hub: hub);
}

Future<void> tearDownNetwork(WidgetTester tester, NetworkSetup setup) async {
  setup.container.dispose();
  await tester.pump(const Duration(minutes: 1));
  await setup.source.controller.close();
}

RealtimeState realtimeOf(NetworkSetup setup) =>
    setup.container.read(campaignRealtimeProvider('c1'));

class RecordingAdapter implements HttpClientAdapter {
  bool? closedWithForce;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => throw UnimplementedError();

  @override
  void close({bool force = false}) => closedWithForce = force;
}
