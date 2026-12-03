import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_end.dart';
import '../theme/stripe.dart';
import '../theme/tokens.dart';
import '../../l10n/core_l10n.dart';
import '../network/connectivity.dart';
import 'realtime_hub.dart';
import 'realtime_provider.dart';

class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ended = ref.watch(sessionEndedProvider);
    final live = ref.watch(campaignRealtimeProvider(campaignId).select((s) => s.status));
    if (!ended && (live == RealtimeStatus.connected || ref.watch(canWriteProvider))) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final tokens = context.tokens;
    Widget action(String label, VoidCallback onPressed, Key key) => TextButton(
      key: key,
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      onPressed: onPressed,
      child: Text(label),
    );
    return StripeBand(
      key: const Key('connection-banner-offline'),
      stripe: tokens.blood,
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, size: 16, color: tokens.bloodText),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.connectionBannerReadOnly)),
            if (ended)
              action(
                l10n.sessionEndedSignIn,
                ref.read(sessionEndProvider.notifier).remind,
                const Key('connection-banner-sign-in'),
              )
            else
              action(
                l10n.connectionBannerRetry,
                () => ref.read(campaignRealtimeProvider(campaignId).notifier).retryNow(),
                const Key('realtime-retry'),
              ),
          ],
        ),
      ),
    );
  }
}
