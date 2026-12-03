import 'package:material_ui/material_ui.dart';

import '../../catalog/data/models.dart' show AbilityScoreMethod;
import '../../catalog/domain/catalog_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class PointBuyDialog extends StatefulWidget {
  const PointBuyDialog({super.key, required this.method});

  final AbilityScoreMethod method;

  @override
  State<PointBuyDialog> createState() => _PointBuyDialogState();
}

class _PointBuyDialogState extends State<PointBuyDialog> {
  AbilityScoreMethod get _method => widget.method;

  late final Map<String, int> _scores = {for (final k in abilityKeys) k: _method.min};

  int get _spent => _method.totalCost(_scores.values);

  bool _canIncrease(String key) => _method.canRaise(_scores[key]!, _spent);

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(_method.displayName),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.pointBuyRemaining(_method.budget - _spent, _method.budget),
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
                    onPressed: _scores[key]! > _method.min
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
