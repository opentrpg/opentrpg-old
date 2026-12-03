import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/realtime/live_connection.dart';
import '../../../core/realtime/realtime_hub.dart';
import '../../../core/theme/component_widgets.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';

class ServerLiveConnection extends ConsumerWidget {
  const ServerLiveConnection({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final live = ref.watch(liveConnectionProvider);
    final hasNetwork = ref.watch(connectivityProvider.select((s) => s.hasNetwork));
    final status = hasNetwork ? live.status : RealtimeStatus.offline;
    final idle = hasNetwork && live.campaignId == null && status == RealtimeStatus.disconnected;
    final (key, icon, color, text) = switch (status) {
      RealtimeStatus.connected => (
        'connected',
        Icons.cloud_done_outlined,
        tokens.mossText,
        l10n.serverPageLiveConnected,
      ),
      RealtimeStatus.connecting || RealtimeStatus.reconnecting => (
        'reconnecting',
        Icons.sync,
        tokens.arcaneText,
        l10n.serverPageLiveReconnecting,
      ),
      _ when idle => ('idle', Icons.cloud_outlined, tokens.boneMuted, l10n.serverPageLiveIdle),
      _ => ('offline', Icons.cloud_off_outlined, tokens.bloodText, l10n.serverPageLiveOffline),
    };
    final last = live.lastConnectedAt;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: const Key('server-live'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l10n.serverPageLiveTitle),
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, key: Key('server-live-$key'), style: textTheme.bodyMedium),
            ),
          ],
        ),
        if (status != RealtimeStatus.connected && last != null)
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 2),
            child: Text(
              l10n.serverPageLiveLastConnected(describeDataAge(last.toLocal(), now(), l10n)),
              key: const Key('server-live-last'),
              style: textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
          ),
      ],
    );
  }
}
