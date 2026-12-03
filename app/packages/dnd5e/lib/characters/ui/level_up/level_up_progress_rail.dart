import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../step_rail.dart';
import 'level_up_step_info.dart';

class LevelUpProgressRail extends StatelessWidget {
  const LevelUpProgressRail({
    super.key,
    required this.state,
    required this.steps,
    required this.current,
    required this.onTap,
  });

  final LevelUpState state;
  final List<LevelUpStep> steps;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l = context.l5e;
    return StepRail(
      count: steps.length,
      current: current,
      cellKey: (i) => Key('levelup-dot-${steps[i].id}'),
      onTap: onTap,
      connector: (i) => i <= current ? tokens.ember : tokens.rune,
      dot: (context, i) => Semantics(
        label: levelUpStepTitle(l, state, steps[i]),
        selected: i == current,
        child: CircleAvatar(
          radius: 16,
          backgroundColor: i == current
              ? tokens.ember
              : i < current
              ? tokens.ember.withValues(alpha: 0.35)
              : tokens.stoneRaised,
          child: AppIcon(
            levelUpStepIcon(state, steps[i]),
            size: 18,
            color: i == current ? tokens.obsidian : tokens.bone,
          ),
        ),
      ),
    );
  }
}
