import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/detail_text.dart' show NameWithOriginal;
import '../../../../l10n/core_l10n.dart';
import '../../domain/optional_rules.dart';

class OptionalRuleStepper extends StatelessWidget {
  const OptionalRuleStepper({
    super.key,
    required this.id,
    required this.parameter,
    required this.value,
    required this.onChanged,
    this.style,
  });

  final String id;
  final RuleParameter parameter;
  final int value;
  final ValueChanged<int>? onChanged;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final change = onChanged;
    return Row(
      children: [
        Expanded(
          child: NameWithOriginal(
            l.optionalRuleParameter(parameter.name),
            original: parameter.original?.name,
            style: style,
          ),
        ),
        IconButton(
          key: Key('$id-minus'),
          tooltip: l.optionalRuleDecrease,
          visualDensity: VisualDensity.compact,
          onPressed: change != null && value > parameter.min ? () => change(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 32,
          child: Text('$value', key: Key('$id-value'), textAlign: TextAlign.center),
        ),
        IconButton(
          key: Key('$id-plus'),
          tooltip: l.optionalRuleIncrease,
          visualDensity: VisualDensity.compact,
          onPressed: change != null && value < parameter.max ? () => change(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
