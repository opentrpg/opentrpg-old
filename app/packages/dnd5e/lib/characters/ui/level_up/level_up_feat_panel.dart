import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart' show AvailableNowFilter;

import '../../../catalog/data/models.dart' show titleFromIndex;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../domain/character_format.dart' show abilityAbbreviation;
import '../../models.dart';
import 'level_up_option_list.dart' show levelUpSearchThreshold;
import 'level_up_widgets.dart';

class LevelUpFeatPanel extends StatefulWidget {
  const LevelUpFeatPanel({
    super.key,
    required this.state,
    required this.choice,
    required this.selection,
    required this.controller,
  });

  final LevelUpState state;
  final LevelUpChoice choice;
  final LevelUpSelection selection;
  final LevelUpController controller;

  @override
  State<LevelUpFeatPanel> createState() => LevelUpFeatPanelState();
}

class LevelUpFeatPanelState extends State<LevelUpFeatPanel> {
  bool _availableOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = widget.state;
    final choice = widget.choice;
    final selection = widget.selection;
    final controller = widget.controller;
    if (choice.options.isEmpty) {
      return Text(l.levelUpFeatNone);
    }
    final options = [
      for (final o in choice.options)
        if (!_availableOnly || o.availableNow || selection.feat == o.index) o,
    ];
    final someUnavailable = choice.options.any((o) => !o.availableNow);
    final feat = selection.feat == null ? null : choice.option(selection.feat!);
    final increase = feat?.abilityIncrease;
    Widget card(LevelUpOption option) => LevelUpOptionCard(
      key: Key('levelup-option-${choice.key}-${option.index}'),
      option: option,
      selected: selection.feat == option.index,
      onTap: () => controller.selectFeat(choice, option.index),
    );
    final groups = <String, List<LevelUpOption>>{};
    for (final option in options) {
      final set = choice.alsoFrom.contains(option.setId) ? option.setId! : '';
      (groups[set] ??= []).add(option);
    }
    final otherSets = [
      for (final set in choice.alsoFrom)
        if (groups[set]?.isNotEmpty ?? false) set,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (someUnavailable && choice.options.length > levelUpSearchThreshold)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AvailableNowFilter(
              key: Key('levelup-available-${choice.key}'),
              selected: _availableOnly,
              onChanged: (value) => setState(() => _availableOnly = value),
            ),
          ),
        if (otherSets.isEmpty)
          for (final option in options) card(option)
        else ...[
          if (groups['']?.isNotEmpty ?? false) ...[
            _GroupHeader(l.levelUpFeatGroupFeats, key: const Key('levelup-group-feats')),
            for (final option in groups['']!) card(option),
          ],
          for (final set in otherSets) ...[
            _GroupHeader(
              otherSets.length == 1
                  ? l.levelUpFeatGroupClassOptions
                  : l.levelUpFeatGroupClassOptionsNamed(titleFromIndex(set)),
              key: Key('levelup-group-$set'),
            ),
            for (final option in groups[set]!) card(option),
          ],
        ],
        if (feat != null && increase != null && increase.needsPick) ...[
          const SizedBox(height: 8),
          Text(
            l.levelUpFeatRaises(feat.name, increase.amount),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final ability in increase.options)
                ChoiceChip(
                  key: Key('levelup-feat-ability-$ability'),
                  label: ArrowText(
                    '${abilityAbbreviation(l, ability)} ${state.naturalScore(ability)} → '
                    '${state.naturalScore(ability) + increase.amount}',
                  ),
                  selected: selection.featAbility == ability,
                  onSelected:
                      state.naturalScore(ability) + increase.amount > state.maxScore(ability)
                      ? null
                      : (_) => controller.setFeatAbility(choice, ability),
                ),
            ],
          ),
        ],
        if (feat?.removeSavingThrows case final remove? when remove.asks) ...[
          const SizedBox(height: 8),
          Text(
            l.levelUpFeatLosesSaves(feat!.name, remove.choose),
            key: const Key('levelup-removed-saves-title'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final ability in remove.from.isEmpty ? abilityKeys : remove.from)
                FilterChip(
                  key: Key('levelup-removed-save-$ability'),
                  label: Text(abilityAbbreviation(l, ability)),
                  selected: selection.removedSavingThrows.contains(ability),
                  onSelected: (_) => controller.toggleRemovedSave(choice, ability),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}
