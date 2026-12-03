import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';

class RailHelpButton extends StatelessWidget {
  const RailHelpButton({super.key, required this.highlight, required this.onPressed});

  final bool highlight;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: context.l5e.toolRailHelpTooltip,
      child: Material(
        key: Key(highlight ? 'tool-rail-help-highlight' : 'tool-rail-help-plain'),
        color: highlight ? tokens.arcane.withValues(alpha: 0.3) : tokens.stoneRaised,
        shape: CircleBorder(
          side: highlight ? BorderSide(color: tokens.arcane, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('tool-rail-help'),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 40,
            child: Icon(
              Icons.help_outline,
              size: 22,
              color: highlight ? tokens.bone : tokens.boneMuted,
            ),
          ),
        ),
      ),
    );
  }
}
