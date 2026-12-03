import 'package:flutter/material.dart';

import '../../../l10n/core_l10n.dart';
import '../data/dice_controller.dart';
import '../domain/dice_expression.dart';
import 'dice_history_tile.dart';

List<Widget> diceHistoryChildren(
  BuildContext context, {
  required DiceState state,
  required DiceController controller,
  required void Function(String expression, {String? label, RollKind kind}) onRoll,
}) {
  final l = context.l10n;
  final theme = Theme.of(context);
  return [
    if (state.favorites.isNotEmpty) ...[
      const SizedBox(height: 16),
      Text(l.diceFavorites, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final favorite in state.favorites)
            InputChip(
              key: Key('favorite-$favorite'),
              label: Text(favorite),
              onPressed: () => onRoll(favorite),
              onDeleted: () => controller.toggleFavorite(favorite),
              deleteButtonTooltipMessage: l.diceFavoriteRemove,
            ),
        ],
      ),
    ],
    const SizedBox(height: 16),
    Row(
      children: [
        Expanded(child: Text(l.diceHistory, style: theme.textTheme.titleMedium)),
        if (state.history.isNotEmpty)
          TextButton(
            key: const Key('dice-clear-history'),
            onPressed: controller.clearHistory,
            child: Text(l.diceHistoryClear),
          ),
      ],
    ),
    if (state.history.isEmpty)
      Text(l.diceHistoryEmpty)
    else
      for (var i = 0; i < state.history.length; i++)
        DiceHistoryTile(
          key: Key('history-$i'),
          entry: state.history[i],
          favorite: state.favorites.contains(state.history[i].expression),
          onRoll: () => onRoll(
            state.history[i].expression,
            label: state.history[i].label,
            kind: state.history[i].kind,
          ),
          onFavorite: () => controller.toggleFavorite(state.history[i].expression),
        ),
  ];
}
