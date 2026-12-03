import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show CharacterItem;

import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/entity_slot_fit.dart';
import '../../models.dart';
import 'entity_commands.dart';

String entityItemName(String name) => localizedTerm(GlossaryGroup.items, name, capitalize: true);

class EntityInstallPicker extends ConsumerWidget {
  const EntityInstallPicker({super.key, required this.ownerId, required this.slot});

  final String ownerId;
  final EntitySlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final inventory = ref.watch(inventoryControllerProvider(ownerId));
    final candidates = entitySlotCandidates(slot, inventory.value?.items ?? const []);
    return SafeArea(
      child: ListView(
        key: const Key('entity-install-picker'),
        shrinkWrap: true,
        children: [
          ListTile(title: Text(l.entityInstallPickTitle(slot.name))),
          if (inventory.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (candidates.isEmpty)
            ListTile(key: const Key('entity-install-none'), title: Text(l.entityInstallNone))
          else
            for (final item in candidates)
              ListTile(
                key: Key('entity-install-pick-${item.id}'),
                title: Text(entityItemName(item.effective.name)),
                subtitle: item.effective.subcategory == null
                    ? null
                    : Text(
                        localizedTerm(
                          GlossaryGroup.equipmentCategories,
                          item.effective.subcategory!,
                          capitalize: true,
                        ),
                      ),
                onTap: () => Navigator.of(context).pop(item),
              ),
        ],
      ),
    );
  }
}

Future<void> installInSlot(
  BuildContext context,
  WidgetRef ref,
  CharacterEntity entity,
  EntitySlot slot,
) async {
  final l = context.l5e;
  final owner = entity.ownerCharacterId;
  final item = await showModalBottomSheet<CharacterItem>(
    context: context,
    showDragHandle: true,
    builder: (_) => EntityInstallPicker(ownerId: owner, slot: slot),
  );
  if (item == null || !context.mounted) return;
  await runEntity(
    context,
    ref,
    (r) => r.install(owner, entity.id, slot.key, item.id),
    success: l.entityInstalled(entityItemName(item.effective.name)),
    inventoryOf: owner,
  );
}

Future<void> enhanceInstalled(
  BuildContext context,
  WidgetRef ref,
  CharacterEntity entity,
  EntitySlot slot,
  EntityInstalledItem item,
  List<EntityUpgrade> upgrades,
) async {
  final l = context.l5e;
  final upgrade = await showModalBottomSheet<EntityUpgrade>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(l.entityEnhancePickTitle(entityItemName(item.name)))),
          for (final u in upgrades)
            ListTile(
              key: Key('entity-enhance-pick-${u.index}'),
              title: Text(u.name),
              subtitle: u.enhancementText == null ? null : Text(u.enhancementText!),
              onTap: () => Navigator.of(sheetContext).pop(u),
            ),
        ],
      ),
    ),
  );
  if (upgrade == null || !context.mounted) return;
  await runEntity(
    context,
    ref,
    (r) => r.enhance(entity.ownerCharacterId, entity.id, slot.key, item.itemId, upgrade.index),
    success: l.entityEnhanced(upgrade.name, entityItemName(item.name)),
  );
}
