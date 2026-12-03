import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/errors.dart';
import 'package:signalr_netcore/signalr_client.dart';

import 'event_sequence.dart';
import 'hub_link.dart';
import 'hub_probe.dart';
import 'pinned_http_overrides.dart';
import 'realtime_events.dart';
import 'realtime_hub.dart';

export 'hub_link.dart';

part 'signalr_hub_connecting.dart';

class SignalRRealtimeHub implements RealtimeHub {
  SignalRRealtimeHub({
    required this.endpoint,
    required this.accessToken,
    this.onUnauthorized,
    HubLinkFactory? linkFactory,
    this.startTimeout = const Duration(seconds: 15),
    this.reconnectingTimeout = const Duration(seconds: 45),
    this.stopTimeout = const Duration(seconds: 3),
  }) : _linkFactory = linkFactory ?? _signalRLink;

  final RealtimeEndpoint Function() endpoint;

  final Future<String?> Function() accessToken;

  final Future<void> Function()? onUnauthorized;

  final Duration startTimeout;

  final Duration reconnectingTimeout;

  final Duration stopTimeout;

  final HubLinkFactory _linkFactory;

  static const path = '/hubs/campaign';
  static const eventMethod = hubEventMethod;

  static const keepAliveInterval = Duration(seconds: 15);

  static const serverTimeout = Duration(seconds: 30);

  static const reconnectDelays = [0, 2000, 5000, 10000];

  final _events = StreamController<CampaignEvent>.broadcast();
  final _statuses = StreamController<RealtimeStatus>.broadcast();
  final _sequence = EventSequence();

  HubLink? _connection;
  String? _connectionUrl;
  String? _campaignId;
  String? _joined;
  RealtimeStatus _status = RealtimeStatus.disconnected;
  Future<void> _queue = Future.value();

  int _epoch = 0;
  Timer? _reconnectWatchdog;
  bool _disposed = false;

  @override
  Stream<CampaignEvent> get events => _events.stream;

  @override
  Stream<RealtimeStatus> get statusChanges => _statuses.stream;

  @override
  RealtimeStatus get status => _status;

  @override
  String? get campaignId => _campaignId;

  void _setStatus(RealtimeStatus next) {
    if (_disposed || next == _status) return;
    _status = next;
    _statuses.add(next);
  }

  Future<void> _serial(Future<void> Function() action) {
    final epoch = _epoch;
    final next = _queue.then((_) => epoch == _epoch ? action() : Future<void>.value());
    _queue = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  @override
  Future<void> connect(String campaignId) {
    _campaignId = campaignId;
    _sequence.follow(campaignId);
    return _serial(() => _connect(campaignId));
  }

  @override
  Future<void> restart() {
    if (_disposed) return Future.value();
    _epoch++;
    _queue = Future.value();
    _detach();
    final campaignId = _campaignId;
    if (campaignId == null) {
      _setStatus(RealtimeStatus.disconnected);
      return Future.value();
    }
    _setStatus(RealtimeStatus.connecting);
    return _serial(() => _connect(campaignId));
  }

  static bool isUnauthorized(Object error) => error is HttpError && error.statusCode == 401;

  static HubLink _signalRLink(String url, Future<String> Function() accessToken) {
    final connection = HubConnectionBuilder()
        .withUrl(
          url,
          options: HttpConnectionOptions(accessTokenFactory: accessToken, requestTimeout: 15000),
        )
        .withAutomaticReconnect(retryDelays: reconnectDelays)
        .build();
    connection.keepAliveIntervalInMilliseconds = keepAliveInterval.inMilliseconds;
    connection.serverTimeoutInMilliseconds = serverTimeout.inMilliseconds;
    return SignalRHubLink(connection);
  }

  void _cancelWatchdog() {
    _reconnectWatchdog?.cancel();
    _reconnectWatchdog = null;
  }

  void _detach() {
    final connection = _connection;
    _connection = null;
    _connectionUrl = null;
    _joined = null;
    _cancelWatchdog();
    if (connection != null) unawaited(_stopQuietly(connection));
  }

  Future<void> _stopQuietly(HubLink connection) async {
    try {
      await connection.stop().timeout(stopTimeout);
    } catch (error) {
      debugPrint('Realtime: error while stopping: $error');
    }
  }

  Future<void> _stop() async {
    final connection = _connection;
    _detach();
    _setStatus(RealtimeStatus.disconnected);
    if (connection != null) await _stopQuietly(connection);
  }

  @override
  Future<String> probe() async {
    final target = endpoint();
    if (target.baseUrl.isEmpty) throw StateError('No server configured');
    final token = await accessToken();
    if (token == null || token.isEmpty) throw StateError('Signed out');
    final url = '${target.baseUrl.replaceAll(RegExp(r'/+$'), '')}$path';
    return probeHubTransports(target, url, token);
  }

  @override
  Future<void> disconnect() {
    _campaignId = null;
    return _serial(_stop);
  }

  @override
  Future<void> dispose() async {
    _campaignId = null;
    _cancelWatchdog();
    await _serial(_stop);
    _disposed = true;
    await _events.close();
    await _statuses.close();
  }
}
