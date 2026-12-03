import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/format/term_format.dart';
import '../../models.dart';
import 'entity_commands.dart';
import 'entity_labels.dart';

bool entityOpenSeatsOffered(WidgetRef ref, CharacterDetail c) {
  if (c.occupancy != null || c.status != CharacterStatus.active) return false;
  final auth = ref.watch(authControllerProvider);
  final me = auth is AuthSignedIn ? auth.user.id : null;
  if (me == null || c.ownerUserId != me) return false;
  final vehicles = ref.watch(entityOpenSeatsProvider(c.campaignId)).value ?? const [];
  return vehicles.any((v) => v.ownerCharacterId != c.id);
}

String entityOpenSeatLine(Dnd5eLocalizations l, OpenSeat seat) => [
  entityRoleLabel(l, seat.role),
  if (seat.sizes.isNotEmpty) seat.sizes.map(sizeLabel).join(', '),
  if (seat.fromLevel case final level?) l.entitySeatFromLevel(level),
].join(' · ');

class EntityOpenSeatsButton extends ConsumerWidget {
  const EntityOpenSeatsButton({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: Alignment.centerLeft,
    child: OfflineAware(
      builder: (context, canWrite) => FilledButton.tonalIcon(
        key: const Key('entity-open-seats'),
        icon: const Icon(Icons.event_seat_outlined),
        onPressed: canWrite ? () => enterOpenSeat(context, ref, character) : null,
        label: Text(context.l5e.entityOpenSeatsButton),
      ),
    ),
  );
}

class EntityOpenSeatsPicker extends ConsumerWidget {
  const EntityOpenSeatsPicker({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final seats = ref.watch(entityOpenSeatsProvider(character.campaignId));
    final vehicles = (seats.value ?? const [])
        .where((v) => v.ownerCharacterId != character.id)
        .toList();
    return SafeArea(
      child: ListView(
        key: const Key('entity-open-seats-picker'),
        shrinkWrap: true,
        children: [
          ListTile(title: Text(l.entityOpenSeatsTitle, style: theme.textTheme.titleMedium)),
          if (seats.isLoading && !seats.hasValue)
            const Center(child: CircularProgressIndicator())
          else if (vehicles.isEmpty)
            ListTile(key: const Key('entity-open-seats-none'), title: Text(l.entityOpenSeatsNone)),
          for (final v in vehicles) ...[
            ListTile(
              key: Key('entity-open-vehicle-${v.entityId}'),
              title: Text(v.name, style: theme.textTheme.labelLarge),
              subtitle: Text(
                l.entityOpenSeatsOwner(v.ownerCharacterName),
                style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.boneMuted),
              ),
            ),
            for (final seat in v.seats)
              ListTile(
                key: Key('entity-open-seat-${v.entityId}-${seat.key}'),
                contentPadding: const EdgeInsets.only(left: 32, right: 16),
                title: Text(entityOpenSeatLine(l, seat)),
                trailing: const Icon(Icons.login),
                onTap: () => Navigator.of(context).pop((v, seat)),
              ),
          ],
        ],
      ),
    );
  }
}

Future<void> enterOpenSeat(BuildContext context, WidgetRef ref, CharacterDetail c) async {
  final l = context.l5e;
  final picked = await showModalBottomSheet<(OpenSeatVehicle, OpenSeat)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => EntityOpenSeatsPicker(character: c),
  );
  if (picked == null || !context.mounted) return;
  final (vehicle, seat) = picked;
  await runEntity(
    context,
    ref,
    (r) => r.enterSeat(c.id, vehicle.entityId, seat.key),
    success: l.entityEntered(c.name),
  );
}
