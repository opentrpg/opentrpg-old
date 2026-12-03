import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_end.dart';
import '../cache/stale_data.dart';
import '../../features/campaigns/data/campaigns_repository.dart';
import '../systems/system_registry.dart';
import '../theme/stripe.dart';
import '../theme/tokens.dart';
import '../../l10n/core_l10n.dart';
import '../network/connectivity.dart';
import '../ui/offline_widgets.dart';
import 'realtime_hub.dart';
import 'realtime_provider.dart';

class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key, required this.campaignId, this.now = DateTime.now});

  final String campaignId;

  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(campaignRealtimeProvider(campaignId));
    final ended = ref.watch(sessionEndedProvider);
    if (state.status == RealtimeStatus.connected && !ended) return const SizedBox.shrink();

    Widget action(String label, VoidCallback onPressed, Key key) => TextButton(
      key: key,
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      onPressed: onPressed,
      child: Text(label),
    );
    Widget retryButton() => action(
      l10n.connectionBannerRetry,
      () => ref.read(campaignRealtimeProvider(campaignId).notifier).retryNow(),
      const Key('realtime-retry'),
    );

    if (ended || !ref.watch(canWriteProvider)) {
      return _Strip(
        key: const Key('connection-banner-offline'),
        retrying: false,
        ticking: false,
        builder: (context) => [
          Expanded(child: Text(l10n.connectionBannerReadOnly)),
          if (ended)
            action(
              l10n.sessionEndedSignIn,
              ref.read(sessionEndProvider.notifier).remind,
              const Key('connection-banner-sign-in'),
            )
          else
            retryButton(),
        ],
      );
    }

    final retrying =
        state.status == RealtimeStatus.connecting ||
        state.status == RealtimeStatus.reconnecting ||
        (state.status == RealtimeStatus.disconnected && state.nextRetryAt != null);
    if (retrying) {
      return _Strip(
        key: const Key('connection-banner-reconnecting'),
        retrying: true,
        builder: (context) {
          final next = state.nextRetryAt;
          final seconds = next == null
              ? null
              : (next.difference(now()).inMilliseconds / 1000).ceil();
          final text = seconds == null
              ? l10n.connectionBannerReconnecting
              : l10n.connectionBannerReconnectingIn(seconds < 0 ? 0 : seconds);
          return [Expanded(child: Text(text)), if (next != null) retryButton()];
        },
        ticking: state.nextRetryAt != null,
      );
    }

    final systemScope = ref.watch(campaignSystemUiProvider(campaignId)).staleScope(campaignId);
    DateTime? stale;
    for (final scope in [
      staleTree(CampaignsRepository.campaignPath(campaignId)),
      if (systemScope != null) staleTree(systemScope),
    ]) {
      final since = ref.watch(staleSinceProvider(scope));
      if (since != null && (stale == null || since.isBefore(stale))) stale = since;
    }
    final since = stale ?? state.lastConnectedAt;
    final age = since == null ? null : describeDataAge(since.toLocal(), now());
    final text = age == null ? l10n.connectionBannerOffline : l10n.connectionBannerOfflineAge(age);
    return _Strip(
      key: const Key('connection-banner-offline'),
      retrying: false,
      ticking: false,
      builder: (context) => [Expanded(child: Text(text)), retryButton()],
    );
  }
}

class _Strip extends StatefulWidget {
  const _Strip({super.key, required this.retrying, required this.builder, required this.ticking});

  final bool retrying;
  final bool ticking;

  final List<Widget> Function(BuildContext context) builder;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(_Strip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  void _syncTimer() {
    if (widget.ticking && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!widget.ticking) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final stripe = widget.retrying ? tokens.arcane : tokens.blood;
    final icon = widget.retrying ? tokens.arcaneText : tokens.bloodText;
    return StripeBand(
      stripe: stripe,
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
        child: Row(
          children: [
            Icon(widget.retrying ? Icons.sync : Icons.cloud_off_outlined, size: 16, color: icon),
            const SizedBox(width: 8),
            ...widget.builder(context),
          ],
        ),
      ),
    );
  }
}
