import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

class EntityUpgrades extends StatelessWidget {
  const EntityUpgrades({super.key, required this.entity});

  final CharacterEntity entity;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final u in entity.upgrades)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              [
                u.name,
                l.entityUpgradeLevel(u.level),
                if (u.uses case final uses?)
                  l.entityUpgradeUses(
                    uses.max - uses.used,
                    uses.max,
                    Recharge.fromApi(uses.recharge).labelOf(context.l10n),
                  ),
              ].join(' · '),
              key: Key('entity-upgrade-${u.index}'),
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}

class EntityRepairsInfo extends StatelessWidget {
  const EntityRepairsInfo({super.key, required this.entity});

  final CharacterEntity entity;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final r = entity.repairs;
    final lines = [
      if (r.hasQuick) l.entityRepairQuickLine(r.quickTime!, r.quickLabel ?? ''),
      if (r.shortRestHitDice) l.entityRepairShortRest,
      if (r.longRestFull) l.entityRepairLongRest,
      if (entity.replacement case final replacement?)
        l.entityReplacementCost(replacement.totalText),
    ];
    return Text(
      lines.join(' · '),
      key: Key('entity-repairs-${entity.id}'),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
