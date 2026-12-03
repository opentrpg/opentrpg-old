import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';

class AbilityStepper extends StatelessWidget {
  const AbilityStepper({
    super.key,
    required this.keyPrefix,
    required this.abilityKey,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String keyPrefix;
  final String abilityKey;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        key: Key('$keyPrefix-minus-$abilityKey'),
        tooltip: context.l5e.wizardAbilitiesSubtract,
        visualDensity: VisualDensity.compact,
        onPressed: onMinus,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      SizedBox(
        width: 28,
        child: Text(
          '$value',
          key: Key('$keyPrefix-score-$abilityKey'),
          textAlign: TextAlign.center,
        ),
      ),
      IconButton(
        key: Key('$keyPrefix-plus-$abilityKey'),
        tooltip: context.l5e.wizardAbilitiesAdd,
        visualDensity: VisualDensity.compact,
        onPressed: onPlus,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}

class AbilityValuePicker extends StatelessWidget {
  const AbilityValuePicker({
    super.key,
    required this.keyName,
    required this.values,
    required this.assigned,
    required this.abilityKey,
    required this.onChanged,
  });

  final String keyName;
  final List<int> values;
  final Map<String, int> assigned;
  final String abilityKey;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final taken = {
      for (final e in assigned.entries)
        if (e.key != abilityKey) e.value,
    };
    return DropdownButton<int?>(
      style: controlTextStyle(context),
      key: Key(keyName),
      value: assigned[abilityKey],
      hint: const Text('—'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('—')),
        for (var i = 0; i < values.length; i++)
          if (!taken.contains(i))
            DropdownMenuItem<int?>(
              key: Key('$keyName-slot-$i'),
              value: i,
              child: Text('${values[i]}'),
            ),
      ],
      onChanged: onChanged,
    );
  }
}

class AbilityFinalScore extends StatelessWidget {
  const AbilityFinalScore({super.key, required this.state, required this.abilityKey});

  final WizardState state;
  final String abilityKey;

  @override
  Widget build(BuildContext context) {
    final score = state.finalScore(abilityKey);
    final bonus = state.racialBonuses[abilityKey] ?? 0;
    final text = score == null
        ? '—'
        : '$score (${formatModifier(((score - 10) / 2).floor())})'
              '${bonus == 0 ? '' : context.l5e.wizardAbilitiesRaceBonus('${bonus > 0 ? '+' : ''}$bonus')}';
    return Text(text, key: Key('wizard-final-$abilityKey'), textAlign: TextAlign.end);
  }
}
