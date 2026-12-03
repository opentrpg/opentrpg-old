import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_end.dart';
import 'app_resume_watcher.dart';
import 'connectivity_source.dart';
import 'network_interfaces.dart';

export 'app_resume_watcher.dart';
export 'connectivity_source.dart';
export 'network_interfaces.dart';

@immutable
class ConnectivityStatus {
  const ConnectivityStatus({
    this.hasNetwork = true,
    this.lastRequestFailed = false,
    this.network = NetworkInterfaces.unknown,
    this.networkGeneration = 0,
  });

  final bool hasNetwork;

  final bool lastRequestFailed;

  final NetworkInterfaces network;

  final int networkGeneration;

  bool get isOffline => !hasNetwork || lastRequestFailed;

  ConnectivityStatus copyWith({
    bool? hasNetwork,
    bool? lastRequestFailed,
    NetworkInterfaces? network,
    int? networkGeneration,
  }) => ConnectivityStatus(
    hasNetwork: hasNetwork ?? this.hasNetwork,
    lastRequestFailed: lastRequestFailed ?? this.lastRequestFailed,
    network: network ?? this.network,
    networkGeneration: networkGeneration ?? this.networkGeneration,
  );

  @override
  bool operator ==(Object other) =>
      other is ConnectivityStatus &&
      other.hasNetwork == hasNetwork &&
      other.lastRequestFailed == lastRequestFailed &&
      other.network == network &&
      other.networkGeneration == networkGeneration;

  @override
  int get hashCode => Object.hash(hasNetwork, lastRequestFailed, network, networkGeneration);
}

class ConnectivityController extends Notifier<ConnectivityStatus> {
  NetworkInterfaces? _known;

  @override
  ConnectivityStatus build() {
    _known = null;
    final source = ref.watch(connectivitySourceProvider);
    final subscription = source.changes.listen(_onInterfaces, onError: (Object _) {});
    ref.onDispose(subscription.cancel);
    final resumes = ref.watch(appResumedAfterBackgroundProvider).listen((_) => networkChanged());
    ref.onDispose(resumes.cancel);
    unawaited(_initialCheck(source));
    return const ConnectivityStatus();
  }

  Future<void> _initialCheck(ConnectivitySource source) async {
    try {
      final interfaces = await source.current();
      if (!ref.mounted || _known != null) return;
      _known = interfaces;
      _set(state.copyWith(hasNetwork: interfaces.hasNetwork, network: interfaces));
    } catch (_) {}
  }

  void _onInterfaces(NetworkInterfaces interfaces) {
    final previous = _known;
    _known = interfaces;
    if (previous == interfaces) return;
    _set(
      ConnectivityStatus(
        hasNetwork: interfaces.hasNetwork,
        network: interfaces,
        networkGeneration: previous == null ? state.networkGeneration : state.networkGeneration + 1,
      ),
    );
  }

  void networkChanged() => _set(
    state.copyWith(lastRequestFailed: false, networkGeneration: state.networkGeneration + 1),
  );

  void reportRequestFailed() => _set(state.copyWith(lastRequestFailed: true));

  void reportRequestSucceeded() => _set(state.copyWith(hasNetwork: true, lastRequestFailed: false));

  void _set(ConnectivityStatus next) {
    if (ref.mounted && next != state) state = next;
  }
}

final connectivityProvider = NotifierProvider<ConnectivityController, ConnectivityStatus>(
  ConnectivityController.new,
);

final canWriteProvider = Provider<bool>(
  (ref) => !ref.watch(connectivityProvider).isOffline && !ref.watch(sessionEndedProvider),
);
