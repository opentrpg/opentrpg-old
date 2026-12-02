import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_icon.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/tokens.dart';
import 'activity_repository.dart';

final _time = DateFormat('HH:mm');

/// The dice rolled at the table, newest first: who, what for and the result.
/// Live (`activity.logged`); the server keeps the last ones of the campaign
/// until it restarts. [limit] shows only the latest ones.
class RollHistoryList extends ConsumerWidget {
  const RollHistoryList({super.key, required this.campaignId, this.limit, this.shrinkWrap = false});

  final String campaignId;
  final int? limit;

  /// Inside another scroll (a card of "Mesa del DM").
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final history = ref.watch(activityHistoryProvider(campaignId));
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
          child: const Text('No se pudieron cargar las tiradas. Reintentar'),
        ),
      ),
      data: (entries) {
        final rolls = [
          for (final e in entries)
            if (e.kind == ActivityKind.roll) e,
        ];
        final shown = limit == null ? rolls : rolls.take(limit!).toList();
        if (shown.isEmpty) {
          return message('Todavía nadie tiró. Las tiradas hechas desde las hojas de los personajes aparecen acá.');
        }
        return ListView.separated(
          key: const Key('roll-history'),
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.zero,
          itemCount: shown.length,
          separatorBuilder: (_, _) => Divider(height: 1, color: tokens.rune),
          itemBuilder: (context, i) => _RollTile(entry: shown[i]),
        );
      },
    );
  }
}

class _RollTile extends StatelessWidget {
  const _RollTile({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    // "18 · ¡crítico! · 1d20+5 → [13] + 5": the total apart, big.
    final parts = (entry.detail ?? '').split(' · ');
    final total = parts.first;
    final rest = parts.skip(1).join(' · ');
    final critical = rest.contains('¡crítico!');
    final fumble = rest.startsWith('pifia');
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
                    [if (at != null) _time.format(at.toLocal()), if (rest.isNotEmpty) rest].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            total,
            style: theme.textTheme.titleLarge?.copyWith(
              color: critical ? tokens.oldGold : (fumble ? tokens.blood : tokens.bone),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
