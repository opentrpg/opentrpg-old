import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../height_weight_fields.dart';
import 'wizard_widgets.dart';
import '../../../ui/measure_format.dart';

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
          for (final race in list) ...[
            WizardChoiceCard(
              key: Key('race-${race.index}'),
              source: race.source,
              selected: race.index == state.raceIndex,
              title: race.displayName,
              lines: [
                if (race.speed != null) l.wizardRaceSpeed(formatFeet(race.speed!)),
                if (race.abilityBonuses.isNotEmpty) bonusesText(l, race.abilityBonuses),
              ],
              onTap: () => controller.selectRace(race.index),
              infoKey: Key('detail-race-${race.index}'),
              onInfo: () => openRaceDetail(context, race.index),
            ),
            if (race.index == state.raceIndex && (state.race?.subraces.isNotEmpty ?? false))
              _Subraces(state: state, controller: controller),
          ],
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

class _Subraces extends StatelessWidget {
  const _Subraces({required this.state, required this.controller});

  final WizardState state;
  final CharacterWizardController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final race = state.race!;
    return Padding(
      key: const Key('wizard-subraces'),
      padding: const EdgeInsetsDirectional.only(start: 24, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wizardSubrace,
            key: const Key('wizard-subrace-title'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: state.showsErrorsOf(WizardStep.race) && state.subraceIndex == null
                  ? theme.colorScheme.error
                  : null,
            ),
          ),
          const SizedBox(height: 4),
          for (final sub in race.subraces)
            WizardChoiceCard(
              key: Key('subrace-${sub.index}'),
              selected: sub.index == state.subraceIndex,
              title: sub.displayName,
              lines: [if (sub.abilityBonuses.isNotEmpty) bonusesText(l, sub.abilityBonuses)],
              onTap: () => controller.selectSubrace(sub.index),
              infoKey: Key('detail-subrace-${sub.index}'),
              onInfo: () => openSubraceDetail(context, sub, raceName: race.displayName),
            ),
        ],
      ),
    );
  }
}
