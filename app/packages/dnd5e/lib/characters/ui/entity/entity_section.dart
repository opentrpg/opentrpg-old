import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import 'entity_card.dart';
import 'entity_commands.dart';
import 'entity_form_picker.dart';
import 'entity_occupancy_card.dart';
import 'entity_open_seats.dart';

export 'entity_card.dart';
export 'entity_cover_badge.dart';
export 'entity_occupancy_card.dart';
export 'entity_open_seats.dart';

class EntitySection extends ConsumerWidget {
  const EntitySection({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  static bool shows(CharacterDetail c) =>
      c.entities.isNotEmpty || c.entityGrants.any((g) => !g.created) || c.occupancy != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final occupancy = c.occupancy;
    final foreign = occupancy != null && occupancy.ownerCharacterId != c.id;
    return Column(
      key: const Key('entity-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (foreign) EntityOccupancyCard(character: c, occupancy: occupancy, canEdit: canEdit),
        for (final e in c.entities)
          EntityCard(entity: e, character: c, canEdit: canEdit, isDm: isDm),
        for (final g in c.entityGrants)
          if (!g.created)
            CombatCard(
              key: Key('entity-grant-${g.key}'),
              title: g.name,
              original: g.originalName,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.isForm ? l.entityGrantForm : l.entityGrantVehicle),
                  const SizedBox(height: 8),
                  OfflineAware(
                    builder: (context, canWrite) => FilledButton(
                      key: Key('entity-grant-action-${g.key}'),
                      onPressed: canWrite && canEdit && (!g.isForm || occupancy == null)
                          ? () => g.isForm
                                ? takeForm(context, ref, c, g)
                                : runEntity(
                                    context,
                                    ref,
                                    (r) => r.create(c.id, g.key),
                                    success: l.entityBuilt(g.name),
                                  )
                          : null,
                      child: Text(g.isForm ? l.entityGrantTakeForm : l.entityGrantBuild),
                    ),
                  ),
                ],
              ),
            ),
        if (entityOpenSeatsOffered(ref, c)) EntityOpenSeatsButton(character: c),
      ],
    );
  }
}

class EntitySectionBlock extends ConsumerWidget {
  const EntitySectionBlock({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
    this.title,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!EntitySection.shows(character) && !entityOpenSeatsOffered(ref, character)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final text?) SectionHeader.flush(text),
        EntitySection(character: character, canEdit: canEdit, isDm: isDm),
      ],
    );
  }
}
