import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../motion/pulse.dart';
import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'realtime_hub.dart';
import 'realtime_provider.dart';

/// Realtime connection status of a campaign in its app bar
/// (`Key('realtime-status')`): a rune seal in healing green that beats
/// ([PulseSeal], "En vivo") when connected and the same seal, still and grey, otherwise (the
/// banner under the app bar explains why).
class RealtimeStatusIcon extends ConsumerWidget {
  const RealtimeStatusIcon({
    super.key,
    required this.campaignId,
    this.size = _size,
    this.padding = _padding,
  });

  /// The seal beside a campaign's role, under its name in the app bar.
  const RealtimeStatusIcon.inline({super.key, required this.campaignId})
    : size = inlineSize,
      padding = 0;

  final String campaignId;

  /// Size of the seal.
  final double size;

  /// Horizontal padding around the seal.
  final double padding;

  /// Width it takes as an app bar action (the icon and its padding).
  static const width = _size + 2 * _padding;

  /// Size of [RealtimeStatusIcon.inline], about a line of `labelMedium`.
  static const inlineSize = 14.0;

  static const _size = 22.0;
  static const _padding = 8.0;

  static String tooltipFor(RealtimeStatus status) => switch (status) {
    RealtimeStatus.connected => 'En vivo',
    RealtimeStatus.connecting => 'Tiempo real: conectando…',
    RealtimeStatus.reconnecting => 'Tiempo real: reconectando…',
    RealtimeStatus.disconnected => 'Tiempo real: sin conexión con el servidor',
    RealtimeStatus.offline => 'Tiempo real: sin red',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(campaignRealtimeProvider(campaignId).select((s) => s.status));
    final tokens = context.tokens;
    final label = tooltipFor(status);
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
