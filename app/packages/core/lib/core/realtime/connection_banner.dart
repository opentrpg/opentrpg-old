import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cache/stale_data.dart';
import '../../features/campaigns/data/campaigns_repository.dart';
import '../systems/system_registry.dart';
import '../theme/contrast.dart';
import '../theme/tokens.dart';
import '../../l10n/core_localizations.dart';
import '../ui/offline_widgets.dart';
import 'realtime_hub.dart';
import 'realtime_provider.dart';

class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key, required this.campaignId, this.now = DateTime.now});

  final String campaignId;

  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    final state = ref.watch(campaignRealtimeProvider(campaignId));
    if (state.status == RealtimeStatus.connected) return const SizedBox.shrink();

    Widget retryButton(Color color) => TextButton(
      key: const Key('realtime-retry'),
      style: TextButton.styleFrom(foregroundColor: color),
      onPressed: () => ref.read(campaignRealtimeProvider(campaignId).notifier).retryNow(),
      child: Text(l10n.connectionBannerRetry),
    );

    final retrying =
        state.status == RealtimeStatus.connecting ||
        state.status == RealtimeStatus.reconnecting ||
        (state.status == RealtimeStatus.disconnected && state.nextRetryAt != null);
    if (retrying) {
      return _Strip(
        key: const Key('connection-banner-reconnecting'),
        retrying: true,
        builder: (context, foreground) {
          final next = state.nextRetryAt;
          final seconds = next == null
              ? null
              : (next.difference(now()).inMilliseconds / 1000).ceil();
          final text = seconds == null
              ? l10n.connectionBannerReconnecting
              : l10n.connectionBannerReconnectingIn(seconds < 0 ? 0 : seconds);
          return [Expanded(child: Text(text)), if (next != null) retryButton(foreground)];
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
      builder: (context, foreground) => [Expanded(child: Text(text)), retryButton(foreground)],
    );
  }
}

class _Strip extends StatefulWidget {
  const _Strip({super.key, required this.retrying, required this.builder, required this.ticking});

  final bool retrying;
  final bool ticking;

  final List<Widget> Function(BuildContext context, Color foreground) builder;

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
    final background = widget.retrying ? tokens.arcane : tokens.blood;
    final foreground = bestOn(background, const [Colors.white, Colors.black]);
    return Material(
      color: background,
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: foreground),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(
                widget.retrying ? Icons.sync : Icons.cloud_off_outlined,
                size: 18,
                color: foreground,
              ),
              const SizedBox(width: 8),
              ...widget.builder(context, foreground),
            ],
          ),
        ),
      ),
    );
  }
}
