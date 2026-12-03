import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/systems/game_system_ui.dart';
import '../../core/systems/system_registry.dart';
import '../../core/theme/app_icon.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/core_l10n.dart';
import '../dice/domain/roll_detail.dart';
import 'activity_repository.dart';

final _time = DateFormat('HH:mm');

class RollHistoryList extends ConsumerWidget {
  const RollHistoryList({super.key, required this.campaignId, this.limit, this.shrinkWrap = false});

  final String campaignId;
  final int? limit;

  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final history = ref.watch(activityHistoryProvider(campaignId));
    final outcomes = ref.watch(campaignSystemUiProvider(campaignId)).rollOutcomes;
    Widget message(String text) => Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(color: tokens.boneMuted),
      ),
    );
    return history.when(
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(activityHistoryProvider(campaignId)),
          child: Text(l.rollHistoryLoadFailed),
        ),
      ),
      data: (entries) {
        final rolls = [
          for (final e in entries)
            if (e.kind == ActivityKind.roll) e,
        ];
        final shown = limit == null ? rolls : rolls.take(limit!).toList();
        if (shown.isEmpty) {
          return message(l.rollHistoryEmpty);
        }
        return ListView.separated(
          key: const Key('roll-history'),
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.zero,
          itemCount: shown.length,
          separatorBuilder: (_, _) => Divider(height: 1, color: tokens.rune),
          itemBuilder: (context, i) => _RollTile(entry: shown[i], outcomes: outcomes),
        );
      },
    );
  }
}

class _RollTile extends StatelessWidget {
  const _RollTile({required this.entry, required this.outcomes});

  final ActivityEntry entry;
  final List<RollOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final roll = RollDetail.parse(entry.detail, outcomes);
    final rest = roll.describe();
    final at = entry.at;
    return Padding(
      key: Key('roll-${entry.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          AppIcon(AppIcons.rune, size: 18, color: tokens.arcane),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [?entry.characterName, entry.title].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(color: tokens.bone),
                ),
                if (rest.isNotEmpty || at != null)
                  Text(
                    [
                      if (at != null) _time.format(at.toLocal()),
                      if (rest.isNotEmpty) rest,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            roll.total,
            style: theme.textTheme.titleLarge?.copyWith(
              color: switch (roll.outcome?.tone) {
                RollTone.success => tokens.oldGold,
                RollTone.failure => tokens.blood,
                null => tokens.bone,
              },
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
