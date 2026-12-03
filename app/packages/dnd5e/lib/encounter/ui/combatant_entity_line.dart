import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../characters/ui/entity/entity_cover_badge.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';

String combatantEntityStats(Dnd5eLocalizations l, CombatantEntity e) => [
  l.combatantEntityHp(e.hitPointsCurrent, e.hitPointsMax),
  if (e.armorClass case final ac?) l.combatantEntityArmorClass(ac),
].join(' · ');

String combatantEntityText(Dnd5eLocalizations l, CombatantEntity e) =>
    '${combatantEntityStats(l, e)} · ${e.name}';

class CombatantEntityLine extends StatelessWidget {
  const CombatantEntityLine({super.key, required this.combatantId, required this.entity});

  final String combatantId;
  final CombatantEntity entity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall
        ?.merge(AppTypography.numeric)
        .copyWith(color: context.tokens.boneMuted, fontWeight: FontWeight.w400);
    return Padding(
      key: Key('combatant-entity-$combatantId'),
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text(
            '${combatantEntityStats(context.l5e, entity)} · ',
            key: Key('combatant-entity-hp-$combatantId'),
            style: style,
            maxLines: 1,
            softWrap: false,
          ),
          Flexible(
            child: Text(
              entity.name,
              key: Key('combatant-entity-name-$combatantId'),
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (entity.cover) ...[
            const SizedBox(width: 6),
            EntityCoverBadge(
              key: Key('combatant-cover-$combatantId'),
              text: entity.coverText,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}
