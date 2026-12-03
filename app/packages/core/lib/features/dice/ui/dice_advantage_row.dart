import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/dice_expression.dart';

List<Widget> diceAdvantageRow(
  BuildContext context, {
  required String note,
  required AdvantageMode mode,
  required ValueChanged<AdvantageMode> onChanged,
}) {
  final l = context.l10n;
  return [
    const SizedBox(height: 8),
    SegmentedButton<AdvantageMode>(
      key: const Key('dice-advantage'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: AdvantageMode.normal, label: Text(l.diceModeNormal)),
        ButtonSegment(value: AdvantageMode.advantage, label: Text(l.diceModeAdvantage)),
        ButtonSegment(value: AdvantageMode.disadvantage, label: Text(l.diceModeDisadvantage)),
      ],
      selected: {mode},
      onSelectionChanged: (s) => onChanged(s.first),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(note, style: Theme.of(context).textTheme.bodySmall),
    ),
  ];
}
