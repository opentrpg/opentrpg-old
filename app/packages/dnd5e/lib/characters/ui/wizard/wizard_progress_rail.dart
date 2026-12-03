import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../data/character_wizard_controller.dart';
import '../step_rail.dart';
import 'wizard_step_info.dart';

class WizardProgressRail extends StatelessWidget {
  const WizardProgressRail({
    super.key,
    required this.steps,
    required this.current,
    required this.label,
    required this.onTap,
  });

  final List<WizardStep> steps;
  final int current;
  final String Function(WizardStep step) label;
  final ValueChanged<WizardStep> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StepRail(
      count: steps.length,
      current: current,
      cellKey: (i) => Key('wizard-dot-${steps[i].name}'),
      onTap: (i) => onTap(steps[i]),
      dot: (context, i) => Semantics(
        label: label(steps[i]),
        selected: i == current,
        child: CircleAvatar(
          radius: 16,
          backgroundColor: i == current
              ? scheme.primary
              : i < current
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          child: AppIcon(
            steps[i].icon,
            size: 18,
            color: i == current ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
