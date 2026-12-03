import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/catalog_format.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import '../../models.dart' show abilityKeys;
import 'abilities_roll_inputs.dart';
import 'abilities_widgets.dart';
import 'step_basics.dart' show stepPadding;

class AbilitiesStep extends ConsumerWidget {
  const AbilitiesStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final theme = Theme.of(context);
    final showErrors = state.showsErrorsOf(WizardStep.abilities);
    bool unassigned(String key) => switch (state.method) {
      AbilityMethod.standardArray => state.arrayScores[key] == null,
      AbilityMethod.rolled => state.rollAssignment[key] == null,
      AbilityMethod.manual => (state.manualScores[key] ?? 0) < 1 || state.manualScores[key]! > 20,
      AbilityMethod.pointBuy => false,
    };

    return ListView(
      key: const Key('step-abilities'),
      padding: stepPadding,
      children: [
        SegmentedButton<AbilityMethod>(
          key: const Key('wizard-method'),
          showSelectedIcon: false,
          segments: [
            for (final m in AbilityMethod.values)
              ButtonSegment(
                value: m,
                tooltip: m.labelOf(l),
                label: Text(m.shortLabelOf(l), maxLines: 1, softWrap: false),
              ),
          ],
          selected: {state.method},
          onSelectionChanged: (value) => controller.setMethod(value.first),
        ),
        const SizedBox(height: 8),
        Text(
          state.method.helpOf(l),
          key: const Key('wizard-method-help'),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (state.method == AbilityMethod.pointBuy)
          Text(
            l.wizardAbilitiesPointsLeft(pointBuyBudget - state.pointBuySpent, pointBuyBudget),
            key: const Key('wizard-pb-remaining'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: showErrors && state.pointBuySpent > pointBuyBudget
                  ? theme.colorScheme.error
                  : null,
            ),
          ),
        if (state.method == AbilityMethod.standardArray)
          Text(
            l.wizardAbilitiesAssignArray(standardArray.join(', ')),
            style: theme.textTheme.bodyMedium,
          ),
        if (state.method == AbilityMethod.rolled) ...[
          Text(
            l.wizardAbilitiesRollHelp,
            key: const Key('roll-help'),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          AbilityRollInputs(state: state, onChanged: controller.setRollInput),
          const SizedBox(height: 8),
          if (state.rollValues != null)
            Text(
              l.wizardAbilitiesSorted(state.rollValues!.join(', ')),
              key: const Key('roll-sorted'),
              style: theme.textTheme.bodyMedium,
            ),
        ],
        const SizedBox(height: 4),
        if (state.method != AbilityMethod.rolled || state.rollValues != null)
          for (final key in abilityKeys)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      abilityLabel(l, key),
                      key: Key('wizard-ability-label-$key'),
                      style: showErrors && unassigned(key)
                          ? TextStyle(color: theme.colorScheme.error)
                          : null,
                    ),
                  ),
                  switch (state.method) {
                    AbilityMethod.pointBuy => AbilityStepper(
                      keyPrefix: 'wizard-pb',
                      abilityKey: key,
                      value: state.pointBuyScores[key] ?? pointBuyMin,
                      onMinus: state.pointBuyScores[key]! > pointBuyMin
                          ? () => controller.changePointBuy(key, -1)
                          : null,
                      onPlus: _canRaise(state, key)
                          ? () => controller.changePointBuy(key, 1)
                          : null,
                    ),
                    AbilityMethod.manual => AbilityStepper(
                      keyPrefix: 'wizard-manual',
                      abilityKey: key,
                      value: state.manualScores[key] ?? 10,
                      onMinus: (state.manualScores[key] ?? 10) > 1
                          ? () => controller.setManualScore(key, state.manualScores[key]! - 1)
                          : null,
                      onPlus: (state.manualScores[key] ?? 10) < 20
                          ? () => controller.setManualScore(key, state.manualScores[key]! + 1)
                          : null,
                    ),
                    AbilityMethod.standardArray => AbilityValuePicker(
                      keyName: 'wizard-array-$key',
                      values: standardArray,
                      assigned: {
                        for (final e in state.arrayScores.entries)
                          e.key: standardArray.indexOf(e.value),
                      },
                      abilityKey: key,
                      onChanged: (slot) =>
                          controller.assignArray(key, slot == null ? null : standardArray[slot]),
                    ),
                    AbilityMethod.rolled => AbilityValuePicker(
                      keyName: 'wizard-roll-$key',
                      values: state.rollValues ?? const [],
                      assigned: state.rollAssignment,
                      abilityKey: key,
                      onChanged: (slot) => controller.assignRoll(key, slot),
                    ),
                  },
                  Expanded(
                    flex: 3,
                    child: AbilityFinalScore(state: state, abilityKey: key),
                  ),
                ],
              ),
            ),
        if (state.racialBonuses.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.wizardAbilitiesRacialApplied(
                state.racialBonuses.entries
                    .map((e) => '${abilityLabel(l, e.key)} +${e.value}')
                    .join(', '),
              ),
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  bool _canRaise(WizardState state, String key) {
    final score = state.pointBuyScores[key] ?? pointBuyMin;
    if (score >= pointBuyMax) return false;
    return pointBuyCost(score + 1) - pointBuyCost(score) <= pointBuyBudget - state.pointBuySpent;
  }
}
