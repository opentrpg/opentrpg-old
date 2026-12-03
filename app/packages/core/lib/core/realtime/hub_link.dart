import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';

const hubEventMethod = 'campaignEvent';

typedef RealtimeEndpoint = ({String baseUrl, String? pinnedFingerprint});

abstract interface class HubLink {
  HubConnectionState? get state;

  Future<void> start();

  Future<void> stop();

  Future<Object?> invoke(String method, List<Object?> args);

  void onEvent(void Function(List<Object?>? arguments) handler);

  void onReconnecting(void Function() handler);

  void onReconnected(void Function() handler);

  void onClose(void Function() handler);
}

typedef HubLinkFactory = HubLink Function(String url, Future<String> Function() accessToken);

class SignalRHubLink implements HubLink {
  SignalRHubLink(this._connection);

  final HubConnection _connection;

  @override
  HubConnectionState? get state => _connection.state;

  @override
  Future<void> start() async => _connection.start();

  @override
  Future<void> stop() => _connection.stop();

  @override
  Future<Object?> invoke(String method, List<Object?> args) =>
      _connection.invoke(method, args: [for (final arg in args) arg ?? const _JsonNull()]);

  @override
  void onEvent(void Function(List<Object?>? arguments) handler) =>
      _connection.on(hubEventMethod, handler);

  @override
  void onReconnecting(void Function() handler) => _connection.onreconnecting(({error}) {
    debugPrint('Realtime: reconnecting after $error');
    handler();
  });

  @override
  void onReconnected(void Function() handler) =>
      _connection.onreconnected(({connectionId}) => handler());

  @override
  void onClose(void Function() handler) => _connection.onclose(({error}) => handler());
}

class _JsonNull {
  const _JsonNull();

  Object? toJson() => null;
}
