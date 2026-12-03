import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../l10n/core_localizations.dart';
import '../network/connectivity.dart';

@immutable
class NetworkReport {
  const NetworkReport({required this.network, this.host, this.addresses = const [], this.error});

  final NetworkInterfaces network;
  final String? host;
  final List<String> addresses;
  final String? error;

  String networkLine(CoreLocalizations l10n) => l10n.diagnosticsNetworkLine(network.label(l10n));

  String? resolutionLine(CoreLocalizations l10n) {
    final host = this.host;
    if (host == null) return null;
    if (error != null) return l10n.diagnosticsResolveFailed(host, error!);
    final found = addresses.isEmpty ? l10n.diagnosticsNoAddresses : addresses.join(', ');
    return l10n.diagnosticsResolved(host, found);
  }

  String? hint(CoreLocalizations l10n) {
    if (!network.kinds.contains(NetworkKind.mobile) || network.kinds.contains(NetworkKind.vpn)) {
      return null;
    }
    if (!addresses.any(isPrivateAddress)) return null;
    return l10n.diagnosticsPrivateIpHint;
  }

  static bool isPrivateAddress(String address) {
    final parsed = InternetAddress.tryParse(address);
    if (parsed == null) return false;
    if (parsed.isLoopback || parsed.isLinkLocal) return true;
    final bytes = parsed.rawAddress;
    if (parsed.type == InternetAddressType.IPv4) {
      return bytes[0] == 10 ||
          (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
          (bytes[0] == 192 && bytes[1] == 168) ||
          (bytes[0] == 100 && bytes[1] >= 64 && bytes[1] <= 127);
    }
    return (bytes[0] & 0xfe) == 0xfc;
  }
}
