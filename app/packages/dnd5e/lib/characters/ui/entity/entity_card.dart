import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import 'entity_commands.dart';
import 'entity_controls.dart';
import 'entity_hp_tracker.dart';
import 'entity_info.dart';
import 'entity_menu.dart';
import 'entity_seats.dart';
import 'entity_slots.dart';
import 'entity_vitals.dart';

class EntityCard extends ConsumerWidget {
  const EntityCard({
    super.key,
    required this.entity,
    required this.character,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterEntity entity;
  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final e = entity;
    final can = e.permissions;
    Widget part(String title, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 2),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: context.tokens.boneMuted),
          ),
        ),
        child,
      ],
    );
    return CombatCard(
      key: Key('entity-card-${e.id}'),
      title: e.name,
      original: e.originalName,
      trailing: can.canRepair && !e.isForm ? EntityMenu(entity: e) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntityVitals(entity: e),
          if (can.canRepair &&
              e.status == EntityStatus.inactive &&
              e.repairs.hasQuick &&
              !e.quickRepair)
            Align(
              alignment: Alignment.centerLeft,
              child: OfflineAware(
                builder: (context, canWrite) => OutlinedButton(
                  key: Key('entity-quick-repair-${e.id}'),
                  onPressed: canWrite
                      ? () => runEntity(
                          context,
                          ref,
                          (r) => r.quickRepair(e.ownerCharacterId, e.id),
                          success: l.entityQuickRepairDone,
                        )
                      : null,
                  child: Text(l.entityQuickRepair),
                ),
              ),
            ),
          if (canEdit) EntityHpTracker(entity: e, canRepair: can.canRepair),
          if (e.isForm && character.occupancy?.entity.id == e.id)
            Align(
              alignment: Alignment.centerRight,
              child: OfflineAware(
                builder: (context, canWrite) => TextButton(
                  key: Key('entity-form-leave-${e.id}'),
                  onPressed: canWrite && canEdit
                      ? () => runEntity(
                          context,
                          ref,
                          (r) => r.exit(character.id),
                          success: l.entityLeft(e.name),
                        )
                      : null,
                  child: Text(l.entityFormLeave),
                ),
              ),
            ),
          if (!e.isForm && e.seats.isNotEmpty)
            part(
              l.entitySeatsTitle,
              EntitySeats(entity: e, character: character, canEdit: canEdit, isDm: isDm),
            ),
          if (e.order case final order? when order.orders.isNotEmpty)
            part(
              l.entityOrdersTitle,
              EntityOrders(entity: e, order: order, canEdit: can.canToggle),
            ),
          if (e.slots.isNotEmpty) part(l.entitySlotsTitle, EntitySlots(entity: e)),
          if (e.upgrades.isNotEmpty) part(l.entityUpgradesTitle, EntityUpgrades(entity: e)),
          if (e.toggles.isNotEmpty)
            part(l.entityTogglesTitle, EntityToggles(entity: e, canEdit: can.canToggle)),
          if (!e.repairs.isEmpty || e.replacement != null)
            part(l.entityRepairsTitle, EntityRepairsInfo(entity: e)),
        ],
      ),
    );
  }
}
