import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../../l10n/dnd5e_l10n.dart';

String criticalDamage(String expression, {required bool critical}) {
  if (!critical) return expression;
  return DiceExpression.tryParse(expression)?.doubleDice().toString() ?? expression;
}

class CriticalDamageRoll extends StatefulWidget {
  const CriticalDamageRoll({
    super.key,
    required this.expression,
    required this.label,
    required this.keyPrefix,
  });

  final String expression;
  final String label;
  final String keyPrefix;

  @override
  State<CriticalDamageRoll> createState() => _CriticalDamageRollState();
}

class _CriticalDamageRollState extends State<CriticalDamageRoll> {
  bool _critical = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final expression = criticalDamage(widget.expression, critical: _critical);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonalIcon(
          key: Key('${widget.keyPrefix}-roll'),
          style: tonalButtonStyle(context),
          onPressed: () => rollAndShow(
            context,
            expression,
            label: _critical ? l.criticalDamageRollCriticalLabel(widget.label) : widget.label,
          ),
          icon: const AppIcon(AppIcons.dice, size: 20),
          label: Text(l.criticalDamageRollRoll(expression)),
        ),
        FilterChip(
          key: Key('${widget.keyPrefix}-critical'),
          label: Text(l.criticalDamageRollCritical),
          tooltip: l.criticalDamageRollTooltip,
          selected: _critical,
          onSelected: (value) => setState(() => _critical = value),
        ),
      ],
    );
  }
}
