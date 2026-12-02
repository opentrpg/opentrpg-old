import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/systems/system_registry.dart';
import '../../core/theme/app_icon.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/tokens.dart';
import 'dm_feed.dart';

/// The DM's notices in the bottom right corner of the desktop app: rolls,
/// abilities and hit points of the players of [campaignId] as they happen.
/// Only mounted for a DM or the Owner.
class DmFeedOverlay extends ConsumerWidget {
  const DmFeedOverlay({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hitPoints = ref.watch(campaignSystemUiProvider(campaignId)).partyHitPoints(campaignId);
    if (hitPoints != null) {
      // Seen at once (to remember them), then on every change of the party.
      final now = ref.watch(hitPoints);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) ref.read(dmFeedProvider.notifier).onHitPoints(campaignId, now);
      });
    }
    final notices = ref.watch(dmFeedProvider);
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 320,
          child: Column(
            key: const Key('dm-feed'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final n in notices)
                Padding(
                  key: ValueKey(n.id),
                  padding: const EdgeInsets.only(top: 8),
                  child: _NoticeCard(notice: n),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends ConsumerWidget {
  const _NoticeCard({required this.notice});

  final DmNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final (icon, accent) = switch (notice.kind) {
      DmNoticeKind.roll => (AppIcons.rune, tokens.arcane),
      DmNoticeKind.ability => (AppIcons.sparkles, tokens.oldGold),
      DmNoticeKind.damage => (AppIcons.splash, tokens.blood),
      DmNoticeKind.healing => (AppIcons.heart, tokens.moss),
    };
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(24 * (1 - t), 0), child: child),
      ),
      child: Material(
        color: tokens.stoneRaised,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: accent.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ref.read(dmFeedProvider.notifier).dismiss(notice.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon(icon, size: 20, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(color: tokens.bone),
                      ),
                      if (notice.body case final body? when body.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            body,
                            style: theme.textTheme.bodyMedium?.copyWith(color: tokens.boneMuted),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
