import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/ui/height_weight_fields.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'wizard_widgets.dart';

class RaceStep extends ConsumerWidget {
  const RaceStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final races = ref.watch(racesProvider(args.campaignId));

    return races.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => WizardLoadError(
        error: error,
        onRetry: () => ref.invalidate(racesProvider(args.campaignId)),
      ),
      data: (list) => ListView(
        key: const Key('step-race'),
        padding: stepPadding,
        children: [
          for (final race in list)
            WizardChoiceCard(
              key: Key('race-${race.index}'),
              source: race.source,
              selected: race.index == state.raceIndex,
              title: race.displayName,
              lines: [
                if (race.speed != null) l.wizardRaceSpeed(race.speed!),
                if (race.abilityBonuses.isNotEmpty) bonusesText(l, race.abilityBonuses),
              ],
              onTap: () => controller.selectRace(race.index),
              infoKey: Key('detail-race-${race.index}'),
              onInfo: () => openRaceDetail(context, race.index),
            ),
          if (state.raceIndex != null) ...[
            const SizedBox(height: 8),
            if (state.race == null && state.loadError == null)
              const Center(child: CircularProgressIndicator())
            else if (state.loadError != null && state.race == null)
              WizardInlineError(
                message: state.loadError!,
                onRetry: () => controller.selectRace(state.raceIndex!),
              )
            else ...[
              if (state.race!.subraces.isNotEmpty) ...[
                Text(
                  l.wizardSubrace,
                  key: const Key('wizard-subrace-title'),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: state.showsErrorsOf(WizardStep.race) && state.subraceIndex == null
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                for (final sub in state.race!.subraces)
                  WizardChoiceCard(
                    key: Key('subrace-${sub.index}'),
                    selected: sub.index == state.subraceIndex,
                    title: sub.displayName,
                    lines: [if (sub.abilityBonuses.isNotEmpty) bonusesText(l, sub.abilityBonuses)],
                    onTap: () => controller.selectSubrace(sub.index),
                    infoKey: Key('detail-subrace-${sub.index}'),
                    onInfo: () =>
                        openSubraceDetail(context, sub, raceName: state.race!.displayName),
                  ),
              ],
              SwitchListTile(
                key: const Key('wizard-racial-bonuses'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.wizardRacialBonuses),
                subtitle: Text(l.wizardRacialBonusesHint),
                value: state.applyRacialBonuses,
                onChanged: controller.setApplyRacialBonuses,
              ),
              const SizedBox(height: 8),
              HeightWeightFields(
                key: const Key('basics-height-weight'),
                keyPrefix: 'basics',
                initialHeight: state.heightText,
                initialWeight: state.weightText,
                campaignId: args.campaignId,
                raceIndex: state.raceIndex,
                subraceIndex: state.subraceIndex,
                onHeightChanged: controller.setHeightText,
                onWeightChanged: controller.setWeightText,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
