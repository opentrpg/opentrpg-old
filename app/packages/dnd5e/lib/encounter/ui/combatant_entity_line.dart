import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../characters/ui/entity/entity_cover_badge.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';

String combatantEntityText(Dnd5eLocalizations l, CombatantEntity e) => [
  e.name,
  if (e.armorClass case final ac?) l.combatantEntityArmorClass(ac),
  l.combatantEntityHp(e.hitPointsCurrent, e.hitPointsMax),
].join(' · ');

class CombatantEntityLine extends StatelessWidget {
  const CombatantEntityLine({super.key, required this.combatantId, required this.entity});

  final String combatantId;
  final CombatantEntity entity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Flexible(
            child: Text(
              combatantEntityText(context.l5e, entity),
              key: Key('combatant-entity-$combatantId'),
              style: theme.textTheme.bodySmall
                  ?.merge(AppTypography.numeric)
                  .copyWith(color: tokens.boneMuted, fontWeight: FontWeight.w400),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (entity.cover) ...[
            const SizedBox(width: 6),
            EntityCoverBadge(key: Key('combatant-cover-$combatantId')),
          ],
        ],
      ),
    );
  }
}
