import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'entity_commands.dart';
import 'entity_install_picker.dart';
import 'entity_labels.dart';

class EntitySlots extends ConsumerWidget {
  const EntitySlots({super.key, required this.entity, required this.canEdit, this.isDm = false});

  final CharacterEntity entity;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final e = entity;
    final owner = e.ownerCharacterId;
    final enhancements = [
      for (final u in e.upgrades)
        if (u.installedEnhancement) u,
    ];
    return OfflineAware(
      builder: (context, canWrite) {
        final can = canWrite && canEdit && (e.slotWindowOpen || isDm);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entityWindowLabel(l, e),
                    key: Key('entity-window-${e.id}'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (e.slotWindowOpen)
                  TextButton(
                    key: Key('entity-window-close-${e.id}'),
                    onPressed: canWrite && canEdit
                        ? () => runEntity(
                            context,
                            ref,
                            (r) => r.closeWindow(owner, e.id),
                            success: l.entityWindowCloseDone,
                          )
                        : null,
                    child: Text(l.entityWindowClose),
                  ),
              ],
            ),
            for (final slot in e.slots) ...[
              const SizedBox(height: 4),
              Text(
                entitySlotLine(l, slot),
                key: Key('entity-slot-${e.id}-${slot.key}'),
                style: theme.textTheme.bodySmall,
              ),
              for (final item in slot.items)
                ListTile(
                  key: Key('entity-installed-${item.itemId}'),
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 8),
                  title: Text(entityItemName(item.name)),
                  subtitle: item.enhancementName == null
                      ? null
                      : Text(l.entityEnhancementOf(item.enhancementName!)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (enhancements.isNotEmpty)
                        TextButton(
                          key: Key('entity-enhance-${item.itemId}'),
                          onPressed: can
                              ? () => enhanceInstalled(context, ref, e, slot, item, enhancements)
                              : null,
                          child: Text(l.entitySlotEnhance),
                        ),
                      TextButton(
                        key: Key('entity-uninstall-${item.itemId}'),
                        onPressed: can
                            ? () => runEntity(
                                context,
                                ref,
                                (r) => r.uninstall(owner, e.id, slot.key, item.itemId),
                                success: l.entityUninstalled(entityItemName(item.name)),
                                inventoryOf: owner,
                              )
                            : null,
                        child: Text(l.entitySlotUninstall),
                      ),
                    ],
                  ),
                ),
              if (!slot.full)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 8),
                  title: Text(l.entitySlotEmpty(slot.count - slot.items.length)),
                  trailing: FilledButton.tonal(
                    key: Key('entity-install-${e.id}-${slot.key}'),
                    onPressed: can ? () => installInSlot(context, ref, e, slot) : null,
                    child: Text(l.entitySlotInstall),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
