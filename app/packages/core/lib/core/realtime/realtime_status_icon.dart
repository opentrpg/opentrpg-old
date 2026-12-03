import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import '../motion/pulse.dart';
import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'realtime_hub.dart';
import 'realtime_provider.dart';

class RealtimeStatusIcon extends ConsumerWidget {
  const RealtimeStatusIcon({
    super.key,
    required this.campaignId,
    this.size = _size,
    this.padding = _padding,
  });

  const RealtimeStatusIcon.inline({super.key, required this.campaignId})
    : size = inlineSize,
      padding = 0;

  final String campaignId;

  final double size;

  final double padding;

  static const width = _size + 2 * _padding;

  static const inlineSize = 14.0;

  static const _size = 22.0;
  static const _padding = 8.0;

  static String tooltipFor(CoreLocalizations l10n, RealtimeStatus status) => switch (status) {
    RealtimeStatus.connected => l10n.realtimeTooltipConnected,
    RealtimeStatus.connecting => l10n.realtimeTooltipConnecting,
    RealtimeStatus.reconnecting => l10n.realtimeTooltipReconnecting,
    RealtimeStatus.disconnected => l10n.realtimeTooltipDisconnected,
    RealtimeStatus.offline => l10n.realtimeTooltipOffline,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(campaignRealtimeProvider(campaignId).select((s) => s.status));
    final tokens = context.tokens;
    final label = tooltipFor(CoreLocalizations.of(context), status);
    final connected = status == RealtimeStatus.connected;
    final key = switch (status) {
      RealtimeStatus.connected => const Key('realtime-connected'),
      RealtimeStatus.connecting ||
      RealtimeStatus.reconnecting => const Key('realtime-reconnecting'),
      RealtimeStatus.disconnected || RealtimeStatus.offline => const Key('realtime-offline'),
    };
    return Tooltip(
      key: const Key('realtime-status'),
      message: label,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: connected
            ? PulseSeal(key: key, size: size, color: tokens.moss, semanticLabel: label)
            : AppIcon(
                AppIcons.seal,
                key: key,
                color: tokens.inkMuted.withValues(alpha: 0.6),
                size: size,
                semanticLabel: label,
              ),
      ),
    );
  }
}
