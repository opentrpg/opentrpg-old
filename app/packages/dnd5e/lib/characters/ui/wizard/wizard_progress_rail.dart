import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../step_rail.dart';
import 'wizard_step_info.dart';

class WizardProgressRail extends StatelessWidget {
  const WizardProgressRail({
    super.key,
    required this.steps,
    required this.current,
    required this.label,
    required this.notApplicable,
    required this.onTap,
  });

  final List<WizardStep> steps;
  final int current;
  final String Function(WizardStep step) label;
  final bool Function(WizardStep step) notApplicable;
  final ValueChanged<WizardStep> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final l = context.l5e;
    return StepRail(
      count: steps.length,
      current: current,
      cellKey: (i) => Key('wizard-dot-${steps[i].name}'),
      enabled: (i) => !notApplicable(steps[i]),
      onTap: (i) => onTap(steps[i]),
      dot: (context, i) => notApplicable(steps[i])
          ? Tooltip(
              message: l.wizardStepNotApplicable(label(steps[i])),
              child: Container(
                key: Key('wizard-dot-${steps[i].name}-na'),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.rune),
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  steps[i].icon,
                  size: 18,
                  color: tokens.boneMuted.withValues(alpha: 0.38),
                ),
              ),
            )
          : Semantics(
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
