import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/data/models.dart' show AbilityScoreMethod;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';

class AbilityRollInputs extends ConsumerStatefulWidget {
  const AbilityRollInputs({
    super.key,
    required this.state,
    required this.method,
    required this.onChanged,
  });

  final WizardState state;
  final AbilityScoreMethod method;
  final void Function(int index, String text) onChanged;

  @override
  ConsumerState<AbilityRollInputs> createState() => _AbilityRollInputsState();
}

class _AbilityRollInputsState extends ConsumerState<AbilityRollInputs> {
  late final List<TextEditingController> _fields = [
    for (var i = 0; i < 6; i++) TextEditingController(text: widget.state.rollInputs[i]),
  ];

  @override
  void didUpdateWidget(AbilityRollInputs oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (var i = 0; i < 6; i++) {
      final text = widget.state.rollInputs[i];
      if (_fields[i].text != text) _fields[i].text = text;
    }
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  void _rollAll() {
    for (var i = 0; i < 6; i++) {
      final result = rollVirtualDice(
        ref,
        widget.method.diceExpression,
        label: context.l5e.wizardAbilitiesRollLabel(i + 1),
      );
      if (result != null) widget.onChanged(i, '${result.total}');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < 6; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 88,
                  child: TextField(
                    key: Key('roll-score-$i'),
                    controller: _fields[i],
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: context.l5e.wizardAbilitiesRoll(i + 1),
                      errorText:
                          widget.state.rollInputs[i].isEmpty ||
                              widget.method.parseRoll(widget.state.rollInputs[i]) != null
                          ? null
                          : context.l5e.wizardAbilitiesRollRange(
                              widget.method.rollMin,
                              widget.method.rollMax,
                            ),
                    ),
                    onChanged: (t) => widget.onChanged(i, t),
                  ),
                ),
                RollInputButton(
                  key: Key('roll-score-dice-$i'),
                  expression: widget.method.diceExpression,
                  label: context.l5e.wizardAbilitiesRollLabel(i + 1),
                  announce: true,
                  onRolled: (total, _) => widget.onChanged(i, '$total'),
                ),
              ],
            ),
        ],
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const Key('roll-all-scores'),
        onPressed: _rollAll,
        icon: const AppIcon(AppIcons.dice),
        label: Text(context.l5e.wizardAbilitiesRollAll),
      ),
    ],
  );
}
