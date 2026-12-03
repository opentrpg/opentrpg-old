import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/items/domain/items_format.dart';

import '../../../characters/models.dart' show CharacterDetail;
import '../../../characters/ui/combat/combat_support.dart';
import '../../../items/domain/combat_usable.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../../items/item_categories.dart';

class CombatItemsSection extends ConsumerWidget {
  const CombatItemsSection({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  Future<void> _use(BuildContext context, WidgetRef ref, CharacterItem item) async {
    final inventory = ref.read(inventoryControllerProvider(character.id).notifier);
    final sheet = ref.read(characterControllerProvider(character.id).notifier);
    await runCombat(context, () async {
      await inventory.use(item.id);
      await sheet.reload();
    }, success: context.l5e.combatItemsUsed(item.effective.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryControllerProvider(character.id));
    final l = context.l5e;
    return CombatCard(
      title: l.combatItemsTitle,
      child: inventory.when(
        skipLoadingOnReload: true,
        loading: () => const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(inventoryControllerProvider(character.id)),
          child: Text(l.combatItemsLoadError),
        ),
        data: (data) {
          final items = data.items.where(isCombatUsableItem).toList();
          if (items.isEmpty) {
            return Text(l.combatItemsEmpty, key: const Key('combat-items-empty'));
          }
          return Column(
            key: const Key('combat-items'),
            children: [
              for (final item in items)
                ListTile(
                  key: Key('combat-item-${item.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: AppIcon(
                    item.charges != null ? AppIcons.staff : AppIcons.potion,
                    color: context.tokens.boneMuted,
                  ),
                  title: Text(item.effective.name),
                  subtitle: Text(
                    [
                      itemCategoryLabel(item.effective.category),
                      if (item.equipped) l.combatItemsEquipped,
                      if (item.charges != null)
                        l.combatItemsCharges(item.charges!, item.chargesMax ?? item.charges!),
                      if (item.quantity > 1) l.combatItemsQuantity(item.quantity),
                    ].join(' · '),
                  ),
                  trailing: canUse(item)
                      ? OfflineAware(
                          builder: (context, canWrite) => FilledButton.tonal(
                            key: Key('combat-item-use-${item.id}'),
                            style: tonalButtonStyle(context),
                            onPressed: canEdit && canWrite ? () => _use(context, ref, item) : null,
                            child: Text(l.combatItemsUse),
                          ),
                        )
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}
