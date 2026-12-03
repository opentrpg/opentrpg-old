import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';

class EntityCoverBadge extends StatelessWidget {
  const EntityCoverBadge({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l = context.l5e;
    return Tooltip(
      message: text ?? l.entityCoverTooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: tokens.rune),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(AppIcons.shield, size: 14, color: tokens.boneMuted),
              const SizedBox(width: 4),
              Text(
                l.entityCover,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tokens.bone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
