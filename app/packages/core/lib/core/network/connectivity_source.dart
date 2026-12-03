import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network_interfaces.dart';

abstract class ConnectivitySource {
  Future<NetworkInterfaces> current();

  Stream<NetworkInterfaces> get changes;
}

class AlwaysConnectedSource implements ConnectivitySource {
  const AlwaysConnectedSource();

  @override
  Future<NetworkInterfaces> current() async => NetworkInterfaces.unknown;

  @override
  Stream<NetworkInterfaces> get changes => const Stream.empty();
}

class PlatformConnectivitySource implements ConnectivitySource {
  PlatformConnectivitySource([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<NetworkInterfaces> current() async =>
      NetworkInterfaces.fromResults(await _connectivity.checkConnectivity());

  @override
  Stream<NetworkInterfaces> get changes =>
      _connectivity.onConnectivityChanged.map(NetworkInterfaces.fromResults);
}

final connectivitySourceProvider = Provider<ConnectivitySource>(
  (ref) => const AlwaysConnectedSource(),
);
