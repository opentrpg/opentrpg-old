import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import '../combat/hp_bar.dart';
import 'entity_cover_badge.dart';

class EntityHeaderHp extends StatelessWidget {
  const EntityHeaderHp({super.key, required this.occupancy});

  final EntityOccupancy occupancy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final e = occupancy.entity;
    final max = e.hitPointsMax;
    final fraction = max <= 0 ? 0.0 : (e.hitPointsCurrent / max).clamp(0.0, 1.0);
    return Padding(
      key: const Key('entity-header-hp'),
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Row(
        children: [
          Flexible(
            child: OriginalNameSuffix.differs(e.name, e.originalName)
                ? NameWithOriginal(
                    e.name,
                    original: e.originalName,
                    style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
                  )
                : Text(
                    e.name,
                    style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
          const SizedBox(width: 8),
          Text(
            l.entityHitPoints(e.hitPointsCurrent, max),
            key: const Key('entity-header-hp-value'),
            style: numericStyle(theme.textTheme.labelLarge),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 8,
              child: HpBar(fraction: fraction, current: e.hitPointsCurrent, max: max),
            ),
          ),
          if (occupancy.coverFromOutside) ...[
            const SizedBox(width: 8),
            EntityCoverBadge(text: occupancy.coverText),
          ],
        ],
      ),
    );
  }
}
