import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'entity_commands.dart';
import 'entity_cover_badge.dart';
import 'entity_labels.dart';
import 'entity_seat_picker.dart';

class EntitySeats extends ConsumerWidget {
  const EntitySeats({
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
    final theme = Theme.of(context);
    final e = entity;
    final open = e.status != EntityStatus.lost;
    final seated = character.occupancy != null;
    return OfflineAware(
      builder: (context, canWrite) {
        final can = canWrite && canEdit;
        final seatOthers = canWrite && e.permissions.canSeat;
        Widget row(String label, {Key? key, Widget? badge, Widget? action}) => Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(label, key: key, style: theme.textTheme.bodyMedium),
              ),
              if (badge != null) ...[badge, const SizedBox(width: 8)],
              ?action,
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final seat in e.seats)
              Opacity(
                opacity: seat.available ? 1 : .5,
                child: Column(
                  key: Key('entity-seat-${e.id}-${seat.key}'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 6),
                    Text(entitySeatLine(l, seat), style: theme.textTheme.bodySmall),
                    for (final o in seat.occupants)
                      row(
                        o.name,
                        key: Key('entity-occupant-${o.characterId}'),
                        badge: o.coverFromOutside ? EntityCoverBadge(text: seat.coverText) : null,
                        action: o.characterId == character.id
                            ? TextButton(
                                key: Key('entity-leave-${o.characterId}'),
                                onPressed: can
                                    ? () => runEntity(
                                        context,
                                        ref,
                                        (r) => r.exit(o.characterId),
                                        success: l.entityLeft(e.name),
                                      )
                                    : null,
                                child: Text(l.entitySeatLeave),
                              )
                            : TextButton(
                                key: Key('entity-unseat-${o.characterId}'),
                                onPressed: seatOthers
                                    ? () => runEntity(
                                        context,
                                        ref,
                                        (r) => r.unseat(e.ownerCharacterId, e.id, o.characterId),
                                        success: l.entityUnseated(o.name),
                                      )
                                    : null,
                                child: Text(l.entitySeatUnseat),
                              ),
                      ),
                    if (seat.free > 0 && seat.available && open)
                      row(
                        l.entitySeatFree(seat.free),
                        action: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (e.permissions.canSeat)
                              TextButton(
                                key: Key('entity-seat-other-${e.id}-${seat.key}'),
                                onPressed: seatOthers
                                    ? () => seatOther(
                                        context,
                                        ref,
                                        character.campaignId,
                                        e,
                                        seat,
                                        everyone: isDm,
                                      )
                                    : null,
                                child: Text(l.entitySeatOther),
                              ),
                            if (!seated)
                              FilledButton.tonal(
                                key: Key('entity-enter-${e.id}-${seat.key}'),
                                onPressed: can
                                    ? () => runEntity(
                                        context,
                                        ref,
                                        (r) => r.enterSeat(character.id, e.id, seat.key),
                                        success: l.entityEntered(character.name),
                                      )
                                    : null,
                                child: Text(l.entitySeatEnter),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
