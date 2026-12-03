import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';
import 'package:opentrpg_core/core/theme/icon_label.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../models.dart';
import 'level_up_feat_panel.dart';


class LevelUpImprovementPicker extends ConsumerWidget {
  const LevelUpImprovementPicker({super.key, required this.characterId, required this.choice});

  final String characterId;
  final LevelUpChoice choice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(levelUpControllerProvider(characterId));
    final controller = ref.read(levelUpControllerProvider(characterId).notifier);
    final l = context.l5e;
    final selection = state.selectionOf(choice.key);
    return DefaultTabController(
      length: 2,
      initialIndex: selection.mode.index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabBar(
            onTap: (i) => controller.setImprovementMode(choice, ImprovementMode.values[i]),
            tabs: [
              IconTab(
                key: const Key('levelup-tab-asi'),
                icon: AppIcons.levelUp,
                text: l.levelUpImprovementTab,
              ),
              IconTab(
                key: const Key('levelup-tab-feat'),
                icon: AppIcons.seal,
                text: choice.alsoFrom.isEmpty ? l.levelUpFeatTab : l.levelUpFeatOrOptionTab,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (selection.mode == ImprovementMode.asi)
            LevelUpAsiPanel(
              state: state,
              choice: choice,
              selection: selection,
              controller: controller,
            )
          else
            LevelUpFeatPanel(
              state: state,
              choice: choice,
              selection: selection,
              controller: controller,
            ),
        ],
      ),
    );
  }
}

class LevelUpAsiPanel extends StatelessWidget {
  const LevelUpAsiPanel({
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
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final total = selection.asiTotal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.levelUpAsiHint(improvementMaxScore), style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          l.levelUpAsiTotal(total, improvementPoints),
          key: const Key('levelup-asi-total'),
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        for (final ability in abilityKeys)
          Builder(
            builder: (context) {
              final points = selection.asi[ability] ?? 0;
              final score = state.naturalScore(ability);
              final max = state.maxScore(ability);
              final atCap = score + points >= max;
              final canAdd = total < improvementPoints && points < improvementPoints && !atCap;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(abilityLabel(l, ability))),
                    ArrowText(
                      points > 0 ? '$score → ${score + points}' : '$score',
                      key: Key('levelup-asi-score-$ability'),
                      style: theme.textTheme.titleMedium
                          ?.merge(AppTypography.numeric)
                          .copyWith(color: points > 0 ? tokens.moss : null),
                    ),
                    if (atCap)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          l.levelUpAsiCap(max),
                          key: Key('levelup-asi-cap-$ability'),
                          style: theme.textTheme.labelSmall?.copyWith(color: tokens.boneMuted),
                        ),
                      ),
                    IconButton(
                      key: Key('levelup-asi-$ability-minus'),
                      tooltip: l.levelUpAsiRemove,
                      onPressed: points > 0
                          ? () => controller.adjustAsi(choice, ability, -1)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '+$points',
                        textAlign: TextAlign.center,
                        style: AppTypography.numeric,
                      ),
                    ),
                    IconButton(
                      key: Key('levelup-asi-$ability-plus'),
                      tooltip: l.levelUpAsiAdd,
                      onPressed: canAdd ? () => controller.adjustAsi(choice, ability, 1) : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
