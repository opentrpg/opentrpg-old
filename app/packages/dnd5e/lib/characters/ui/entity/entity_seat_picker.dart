import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'entity_commands.dart';

Future<void> seatOther(
  BuildContext context,
  WidgetRef ref,
  String campaignId,
  CharacterEntity entity,
  EntitySeat seat, {
  bool everyone = false,
}) async {
  final l = context.l5e;
  final auth = ref.read(authControllerProvider);
  final me = auth is AuthSignedIn ? auth.user.id : null;
  final inside = {for (final o in entity.occupants) o.characterId};
  final picked = await showModalBottomSheet<CharacterSummary>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final roster =
            ref.watch(campaignCharactersControllerProvider(campaignId)).value ?? const [];
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l.entitySeatPickTitle)),
              for (final c in roster)
                if (!inside.contains(c.id) && (everyone || c.ownerUserId == me))
                  ListTile(
                    key: Key('entity-seat-pick-${c.id}'),
                    title: Text(c.name),
                    onTap: () => Navigator.of(sheetContext).pop(c),
                  ),
            ],
          ),
        );
      },
    ),
  );
  if (picked == null || !context.mounted) return;
  await runEntity(
    context,
    ref,
    (r) => r.enterSeat(picked.id, entity.id, seat.key),
    success: l.entityEntered(picked.name),
  );
}
