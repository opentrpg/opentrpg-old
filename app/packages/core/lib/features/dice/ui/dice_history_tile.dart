import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../data/dice_controller.dart';

class DiceHistoryTile extends ConsumerWidget {
  const DiceHistoryTile({
    super.key,
    required this.entry,
    required this.favorite,
    required this.onRoll,
    required this.onFavorite,
  });

  final DiceHistoryEntry entry;
  final bool favorite;
  final VoidCallback onRoll;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final system = entry.system.isEmpty
        ? ref.watch(defaultGameSystemUiProvider)
        : ref.watch(gameSystemUiProvider(entry.system));
    final note = [for (final badge in entry.badges) system.rollBadgeLabel(badge)]
        .where((text) => text.isNotEmpty)
        .join(' · ');
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: onRoll,
      leading: SizedBox(
        width: 44,
        child: Text(
          '${entry.total}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: switch (entry.tone) {
              RollTone.success => context.tokens.mossText,
              RollTone.failure => scheme.error,
              null => null,
            },
          ),
        ),
      ),
      title: Text(entry.label == null ? entry.expression : '${entry.label} · ${entry.expression}'),
      subtitle: Text(note.isEmpty ? entry.detail : '${entry.detail} · $note'),
      trailing: IconButton(
        tooltip: favorite ? l.diceFavoriteRemove : l.diceFavoriteSave,
        icon: Icon(favorite ? Icons.star : Icons.star_outline),
        onPressed: onFavorite,
      ),
    );
  }
}
