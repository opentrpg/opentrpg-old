import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:opentrpg_core/core/ui/text_format.dart' show joinRichText;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/models.dart' show AbilityScoreMethodKind;
import '../../../catalog/domain/catalog_format.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import '../../models.dart' show abilityKeys;
import 'abilities_method_parts.dart';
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
    final method = state.abilityMethod;
    bool unassigned(String key) => switch (method?.kind) {
      AbilityScoreMethodKind.array => state.arrayScores[key] == null,
      AbilityScoreMethodKind.roll => state.rollAssignment[key] == null,
      AbilityScoreMethodKind.pointBuy => false,
      null => !isTypedScore(state.manualScores[key]),
    };
    final help = method == null
        ? l.wizardControllerHelpManual(typedScoreMin, typedScoreMax)
        : joinRichText(method.description);

    return ListView(
      key: const Key('step-abilities'),
      padding: stepPadding,
      children: [
        if (state.abilityMethods.length > 1)
          AbilityMethodChooser(state: state, onSelected: controller.setMethod)
        else if (method != null)
          Text(
            method.displayName,
            key: const Key('wizard-method-name'),
            style: theme.textTheme.titleMedium,
          ),
        if (help.isNotEmpty) ...[
          const SizedBox(height: 8),
          Paragraphs.text(
            help,
            key: const Key('wizard-method-help'),
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 12),
        ...abilityMethodHeader(context, state, controller, showErrors: showErrors),
        const SizedBox(height: 4),
        if (method?.kind != AbilityScoreMethodKind.roll || state.rollValues != null)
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
                  abilityScoreControl(state, controller, key),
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
}
