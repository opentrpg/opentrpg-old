import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../data/dice_controller.dart';

class DiceHistoryTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l = context.l10n;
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
            color: entry.showsCritical
                ? context.tokens.mossText
                : entry.showsFumble
                ? scheme.error
                : null,
          ),
        ),
      ),
      title: Text(entry.label == null ? entry.expression : '${entry.label} · ${entry.expression}'),
      subtitle: Text(
        entry.natural == null ? entry.detail : '${entry.detail} · ${l.diceNatural(entry.natural!)}',
      ),
      trailing: IconButton(
        tooltip: favorite ? l.diceFavoriteRemove : l.diceFavoriteSave,
        icon: Icon(favorite ? Icons.star : Icons.star_outline),
        onPressed: onFavorite,
      ),
    );
  }
}
