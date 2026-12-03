import 'package:flutter/material.dart';

import '../../catalog/domain/catalog_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';

class PointBuyDialog extends StatefulWidget {
  const PointBuyDialog({super.key});

  @override
  State<PointBuyDialog> createState() => _PointBuyDialogState();
}

class _PointBuyDialogState extends State<PointBuyDialog> {
  final Map<String, int> _scores = {for (final k in abilityKeys) k: pointBuyMin};

  int get _remaining => pointBuyBudget - pointBuyTotal(_scores.values);

  bool _canIncrease(String key) {
    final score = _scores[key]!;
    if (score >= pointBuyMax) return false;
    return pointBuyCost(score + 1) - pointBuyCost(score) <= _remaining;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(l.pointBuyTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.pointBuyRemaining(_remaining, pointBuyBudget),
              key: const Key('point-buy-remaining'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final key in abilityKeys)
              Row(
                children: [
                  Expanded(child: Text(abilityLabel(l, key))),
                  IconButton(
                    key: Key('point-buy-minus-$key'),
                    tooltip: l.pointBuySubtract,
                    onPressed: _scores[key]! > pointBuyMin
                        ? () => setState(() => _scores[key] = _scores[key]! - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${_scores[key]}',
                      key: Key('point-buy-score-$key'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    key: Key('point-buy-plus-$key'),
                    tooltip: l.pointBuyAdd,
                    onPressed: _canIncrease(key)
                        ? () => setState(() => _scores[key] = _scores[key]! + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pointBuyCancel)),
        FilledButton(
          key: const Key('point-buy-apply'),
          onPressed: () => Navigator.of(context).pop<Map<String, int>>(Map.of(_scores)),
          child: Text(l.pointBuyApply),
        ),
      ],
    );
  }
}
