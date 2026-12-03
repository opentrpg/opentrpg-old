import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/format/term_format.dart';
import '../../models.dart';
import 'entity_commands.dart';

class EntityOrders extends ConsumerWidget {
  const EntityOrders({super.key, required this.entity, required this.order, required this.canEdit});

  final CharacterEntity entity;
  final EntityOrder order;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final e = entity;
    return OfflineAware(
      builder: (context, canWrite) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<String>(
            key: Key('entity-order-${e.id}'),
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              for (final o in order.orders)
                ButtonSegment(
                  value: o.key,
                  label: Text(o.label, key: Key('entity-order-${o.key}')),
                ),
            ],
            selected: {?order.current},
            onSelectionChanged: canWrite && canEdit
                ? (picked) {
                    if (picked.isEmpty) return;
                    final key = picked.single;
                    runEntity(
                      context,
                      ref,
                      (r) => r.order(
                        e.ownerCharacterId,
                        e.id,
                        key,
                        distance: key == 'follow' ? order.followMaxDistance : null,
                      ),
                      success: l.entityOrderSaved,
                    );
                  }
                : null,
          ),
          for (final text in [?order.currentText, ?order.text])
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: theme.textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

class EntityToggles extends ConsumerWidget {
  const EntityToggles({super.key, required this.entity, required this.canEdit});

  final CharacterEntity entity;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final e = entity;
    return OfflineAware(
      builder: (context, canWrite) => Column(
        children: [
          for (final t in e.toggles)
            SwitchListTile(
              key: Key('entity-toggle-${t.key}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(t.name),
              subtitle: t.size == null && !t.blocksEntering
                  ? null
                  : Text(
                      [
                        if (t.size != null) sizeLabel(t.size!),
                        if (t.blocksEntering) l.entityToggleBlocks,
                      ].join(' · '),
                    ),
              value: t.on,
              onChanged: canWrite && canEdit
                  ? (on) => runEntity(
                      context,
                      ref,
                      (r) => r.toggle(e.ownerCharacterId, e.id, t.key, on: on),
                      success: on ? l.entityToggleOn(t.name) : l.entityToggleOff(t.name),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
