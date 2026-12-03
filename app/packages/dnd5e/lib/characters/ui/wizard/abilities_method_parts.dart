import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../catalog/data/models.dart' show AbilityScoreMethodKind;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import 'abilities_roll_inputs.dart';
import 'abilities_widgets.dart';

class AbilityMethodChooser extends StatelessWidget {
  const AbilityMethodChooser({super.key, required this.state, required this.onSelected});

  final WizardState state;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    key: const Key('wizard-method'),
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in state.abilityMethods)
        ChoiceChip(
          key: Key('wizard-method-${m.index}'),
          label: Text(m.displayName),
          selected: m.index == state.methodIndex,
          onSelected: (_) => onSelected(m.index),
        ),
    ],
  );
}

List<Widget> abilityMethodHeader(
  BuildContext context,
  WizardState state,
  CharacterWizardController controller, {
  required bool showErrors,
}) {
  final l = context.l5e;
  final theme = Theme.of(context);
  final method = state.abilityMethod;
  if (method == null) return const [];
  return switch (method.kind) {
    AbilityScoreMethodKind.pointBuy => [
      Text(
        l.wizardAbilitiesPointsLeft(method.budget - state.pointBuySpent, method.budget),
        key: const Key('wizard-pb-remaining'),
        style: theme.textTheme.titleMedium?.copyWith(
          color: showErrors && state.pointBuySpent > method.budget ? theme.colorScheme.error : null,
        ),
      ),
    ],
    AbilityScoreMethodKind.array => [
      Text(
        l.wizardAbilitiesAssignArray(method.values.join(', ')),
        style: theme.textTheme.bodyMedium,
      ),
    ],
    AbilityScoreMethodKind.roll => [
      Text(
        method.drop > 0
            ? l.wizardAbilitiesRollHelpDrop('${method.count}d${method.sides}', method.drop)
            : l.wizardAbilitiesRollHelp('${method.count}d${method.sides}'),
        key: const Key('roll-help'),
        style: theme.textTheme.bodyMedium,
      ),
      const SizedBox(height: 8),
      AbilityRollInputs(state: state, method: method, onChanged: controller.setRollInput),
      const SizedBox(height: 8),
      if (state.rollValues != null)
        Text(
          l.wizardAbilitiesSorted(state.rollValues!.join(', ')),
          key: const Key('roll-sorted'),
          style: theme.textTheme.bodyMedium,
        ),
    ],
  };
}

Widget abilityScoreControl(WizardState state, CharacterWizardController controller, String key) {
  final method = state.abilityMethod;
  if (method == null) {
    return AbilityTypedField(
      abilityKey: key,
      value: state.manualScores[key],
      onChanged: (v) => controller.setManualScore(key, v),
    );
  }
  return switch (method.kind) {
    AbilityScoreMethodKind.pointBuy => AbilityStepper(
      keyPrefix: 'wizard-pb',
      abilityKey: key,
      value: state.pointBuyScores[key] ?? method.min,
      onMinus: (state.pointBuyScores[key] ?? method.min) > method.min
          ? () => controller.changePointBuy(key, -1)
          : null,
      onPlus: method.canRaise(state.pointBuyScores[key] ?? method.min, state.pointBuySpent)
          ? () => controller.changePointBuy(key, 1)
          : null,
    ),
    AbilityScoreMethodKind.array => AbilityValuePicker(
      keyName: 'wizard-array-$key',
      values: method.values,
      assigned: state.arrayScores,
      abilityKey: key,
      onChanged: (slot) => controller.assignArray(key, slot),
    ),
    AbilityScoreMethodKind.roll => AbilityValuePicker(
      keyName: 'wizard-roll-$key',
      values: state.rollValues ?? const [],
      assigned: state.rollAssignment,
      abilityKey: key,
      onChanged: (slot) => controller.assignRoll(key, slot),
    ),
  };
}

class AbilityTypedField extends StatefulWidget {
  const AbilityTypedField({
    super.key,
    required this.abilityKey,
    required this.value,
    required this.onChanged,
  });

  final String abilityKey;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  State<AbilityTypedField> createState() => _AbilityTypedFieldState();
}

class _AbilityTypedFieldState extends State<AbilityTypedField> {
  late final _text = TextEditingController(text: widget.value?.toString() ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    child: TextField(
      key: Key('wizard-manual-${widget.abilityKey}'),
      controller: _text,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(hintText: '$typedScoreMin-$typedScoreMax'),
      onChanged: (t) => widget.onChanged(int.tryParse(t.trim())),
    ),
  );
}
