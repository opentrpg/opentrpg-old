part of 'signalr_realtime_hub.dart';

extension _HubConnecting on SignalRRealtimeHub {
  Future<void> _connect(String campaignId, {bool renewed = false}) async {
    if (_disposed || _campaignId != campaignId) return;
    final target = endpoint();
    if (target.baseUrl.isEmpty) throw StateError('No server configured');
    final url = '${target.baseUrl.replaceAll(RegExp(r'/+$'), '')}${SignalRRealtimeHub.path}';

    var connection = _connection;
    if (connection != null &&
        (_connectionUrl != url || connection.state == HubConnectionState.Disconnected)) {
      _detach();
      connection = null;
    }
    if (connection == null) {
      final token = await accessToken();
      if (token == null || token.isEmpty) throw StateError('Signed out');
      if (_disposed || _campaignId != campaignId || _connection != null) return;
      connection = _build(url);
      _connection = connection;
      _connectionUrl = url;
    }

    switch (connection.state) {
      case HubConnectionState.Disconnected:
        _setStatus(RealtimeStatus.connecting);
        try {
          await runWithPinnedCertificate(target, connection.start).timeout(startTimeout);
        } catch (error) {
          if (!identical(_connection, connection)) return;
          debugPrint('Realtime: could not connect: $error');
          _detach();
          if (!renewed && SignalRRealtimeHub.isUnauthorized(error)) {
            await onUnauthorized?.call();
            if (!_disposed && _campaignId == campaignId && _connection == null) {
              return _connect(campaignId, renewed: true);
            }
          }
          if (_connection == null) _setStatus(RealtimeStatus.disconnected);
          rethrow;
        }
      case HubConnectionState.Reconnecting:
        return;
      case HubConnectionState.Connecting ||
          HubConnectionState.Connected ||
          HubConnectionState.Disconnecting ||
          null:
        break;
    }
    if (!identical(_connection, connection)) return;
    try {
      await _join(connection, campaignId);
    } catch (_) {
      if (!identical(_connection, connection)) return;
      _detach();
      _setStatus(RealtimeStatus.disconnected);
      rethrow;
    }
    if (identical(_connection, connection)) _setStatus(RealtimeStatus.connected);
  }

  Future<void> _join(HubLink connection, String campaignId) async {
    final previous = _joined;
    if (previous == campaignId) return;
    if (previous != null) {
      try {
        await connection.invoke('LeaveCampaign', [previous]).timeout(startTimeout);
      } catch (error) {
        debugPrint('Realtime: could not leave $previous: $error');
      }
    }
    _joined = null;
    final current = await connection
        .invoke('JoinCampaign', [campaignId, _sequence.last])
        .timeout(startTimeout);
    if (!identical(_connection, connection)) return;
    _sequence.joined(current);
    _joined = campaignId;
  }

  HubLink _build(String url) {
    final connection = _linkFactory(url, () async => await accessToken() ?? '');

    connection.onEvent((arguments) {
      final raw = arguments == null || arguments.isEmpty ? null : arguments.first;
      if (raw is! Map || _disposed) return;
      for (final event in _sequence.receive(raw)) {
        _events.add(event);
      }
    });
    connection.onReconnecting(() {
      if (!identical(_connection, connection)) return;
      _joined = null;
      _setStatus(RealtimeStatus.reconnecting);
      _reconnectWatchdog?.cancel();
      _reconnectWatchdog = Timer(reconnectingTimeout, () {
        _reconnectWatchdog = null;
        if (!identical(_connection, connection)) return;
        debugPrint('Realtime: reconnection took too long, starting over');
        _detach();
        _setStatus(RealtimeStatus.disconnected);
      });
    });
    connection.onReconnected(() {
      if (!identical(_connection, connection)) return;
      _cancelWatchdog();
      final campaignId = _campaignId;
      if (campaignId == null) return;
      unawaited(
        _serial(() async {
          if (!identical(_connection, connection)) return;
          try {
            await _join(connection, campaignId);
            if (identical(_connection, connection)) _setStatus(RealtimeStatus.connected);
          } catch (error) {
            debugPrint('Realtime: could not join again: $error');
            if (!identical(_connection, connection)) return;
            _detach();
            _setStatus(RealtimeStatus.disconnected);
          }
        }),
      );
    });
    connection.onClose(() {
      if (!identical(_connection, connection)) return;
      _detach();
      _setStatus(RealtimeStatus.disconnected);
    });
    return connection;
  }
}
