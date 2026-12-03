import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/core_localizations.dart';

enum NetworkKind {
  wifi,
  mobile,
  ethernet,
  vpn,
  other;

  String label(CoreLocalizations l10n) => switch (this) {
    wifi => l10n.networkKindWifi,
    mobile => l10n.networkKindMobile,
    ethernet => l10n.networkKindEthernet,
    vpn => l10n.networkKindVpn,
    other => l10n.networkKindOther,
  };
}

@immutable
class NetworkInterfaces {
  const NetworkInterfaces(this.kinds);

  const NetworkInterfaces.none() : kinds = const {};

  static const unknown = NetworkInterfaces({NetworkKind.other});

  final Set<NetworkKind> kinds;

  bool get hasNetwork => kinds.isNotEmpty;

  List<NetworkKind> get _sorted => kinds.toList()..sort((a, b) => a.index.compareTo(b.index));

  String label(CoreLocalizations l10n) =>
      kinds.isEmpty ? l10n.networkNone : _sorted.map((k) => k.label(l10n)).join(' + ');

  factory NetworkInterfaces.fromResults(Iterable<ConnectivityResult> results) => NetworkInterfaces({
    for (final result in results)
      if (result != ConnectivityResult.none)
        switch (result) {
          ConnectivityResult.wifi => NetworkKind.wifi,
          ConnectivityResult.mobile => NetworkKind.mobile,
          ConnectivityResult.ethernet => NetworkKind.ethernet,
          ConnectivityResult.vpn => NetworkKind.vpn,
          _ => NetworkKind.other,
        },
  });

  @override
  bool operator ==(Object other) => other is NetworkInterfaces && setEquals(other.kinds, kinds);

  @override
  int get hashCode => Object.hashAllUnordered(kinds);

  @override
  String toString() =>
      'NetworkInterfaces(${kinds.isEmpty ? 'none' : _sorted.map((k) => k.name).join(' + ')})';
}
