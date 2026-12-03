import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../data/dice_controller.dart';
import '../domain/dice_expression.dart';

DiceResult? rollVirtualDice(WidgetRef ref, String expression, {String? label}) {
  final parsed = DiceExpression.tryParse(
    expression,
    ref.read(defaultGameSystemUiProvider).diceSyntax,
  );
  if (parsed == null) return null;
  final result = parsed.roll(ref.read(diceRandomProvider));
  ref.read(diceControllerProvider.notifier).record(result, label: label);
  return result;
}

class RollInputButton extends ConsumerWidget {
  const RollInputButton({
    super.key,
    required this.expression,
    required this.onRolled,
    this.label,
    this.enabled = true,
    this.announce = false,
  });

  final String expression;

  final void Function(int total, DiceResult result) onRolled;

  final String? label;
  final bool enabled;
  final bool announce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.l10n.rollInputTooltip(expression),
      icon: const AppIcon(AppIcons.dice),
      onPressed: enabled
          ? () {
              final result = rollVirtualDice(ref, expression, label: label);
              if (result == null) return;
              onRolled(result.total, result);
              if (!announce) return;
              final name = label == null ? expression : '$label ($expression)';
              showAppMessage(context, '$name: ${result.breakdown} = ${result.total}');
            }
          : null,
    );
  }
}
