import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

class OverrideBadge extends StatelessWidget {
  const OverrideBadge({super.key, this.tooltip});

  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? context.l10n.effectiveItemOverrideTooltip,
      triggerMode: TooltipTriggerMode.tap,
      child: Icon(Icons.edit_note, size: 18, color: Theme.of(context).colorScheme.primary),
    );
  }
}
