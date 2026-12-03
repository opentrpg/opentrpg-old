import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import 'entity_commands.dart';
import 'entity_cover_badge.dart';
import 'entity_hp_tracker.dart';
import 'entity_labels.dart';
import 'entity_vitals.dart';

class EntityOccupancyCard extends ConsumerWidget {
  const EntityOccupancyCard({
    super.key,
    required this.character,
    required this.occupancy,
    required this.canEdit,
  });

  final CharacterDetail character;
  final EntityOccupancy occupancy;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final e = occupancy.entity;
    return CombatCard(
      key: const Key('entity-occupancy-card'),
      title: l.entityInsideTitle(e.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(entityRoleLabel(l, occupancy.role))),
              if (occupancy.coverFromOutside) EntityCoverBadge(text: occupancy.coverText),
            ],
          ),
          const SizedBox(height: 8),
          EntityVitals(entity: e),
          if (canEdit) EntityHpTracker(entity: e, canRepair: false),
          Align(
            alignment: Alignment.centerRight,
            child: OfflineAware(
              builder: (context, canWrite) => TextButton(
                key: const Key('entity-occupancy-leave'),
                onPressed: canWrite && canEdit
                    ? () => runEntity(
                        context,
                        ref,
                        (r) => r.exit(character.id),
                        success: l.entityLeft(e.name),
                      )
                    : null,
                child: Text(l.entitySeatLeave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
