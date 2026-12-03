import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import '../combat/hp_bar.dart';
import 'entity_labels.dart';

class EntityVitals extends StatelessWidget {
  const EntityVitals({super.key, required this.entity});

  final CharacterEntity entity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final e = entity;
    final max = e.hitPointsMax;
    final fraction = max <= 0 ? 0.0 : (e.hitPointsCurrent / max).clamp(0.0, 1.0);
    final big = numericStyle(theme.textTheme.titleLarge);
    final status = entityStatusLabel(l, e.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [entitySummaryLine(l, e), ?status].join(' · '),
          key: Key('entity-summary-${e.id}'),
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (e.armorClass case final ac?) ...[
              Text(l.entityArmorClass(ac), key: Key('entity-ac-${e.id}'), style: big),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Text(
                l.entityHitPoints(e.hitPointsCurrent, max),
                key: Key('entity-hp-${e.id}'),
                style: big,
              ),
            ),
            if (e.temporaryHitPoints > 0)
              Text(
                l.entityTemporary(e.temporaryHitPoints),
                style: numericStyle(theme.textTheme.labelMedium)
                    ?.copyWith(color: tokens.arcaneText),
              ),
          ],
        ),
        const SizedBox(height: 6),
        HpBar(fraction: fraction, current: e.hitPointsCurrent, max: max),
        if (e.statusText case final text?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              text,
              key: Key('entity-status-${e.id}'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: e.status == EntityStatus.active ? null : tokens.bloodText,
              ),
            ),
          ),
        for (final share in e.sharedDamage)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l.entitySharedDamage(entityRoleOf(l, share.role), share.fraction),
              key: Key('entity-share-${e.id}-${share.role}'),
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
