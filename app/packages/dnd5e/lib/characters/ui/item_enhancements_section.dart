import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show CharacterItem;
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'combat/combat_support.dart';
import 'enhanced_item_tile.dart';
import 'item_enhancement_dialog.dart';

export 'item_enhancement_dialog.dart';

String? enhanceableKind(CharacterItem item) => switch (item.effective.category.toLowerCase()) {
  'weapon' => 'weapon',
  'armor' => 'armor',
  'shield' => 'shield',
  _ => null,
};

class ItemEnhancementsSection extends ConsumerWidget {
  const ItemEnhancementsSection({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  static bool shows(CharacterDetail c) =>
      c.itemEnhancements.isNotEmpty || c.itemEnhancementFeature != null || c.grafts.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final feature = c.itemEnhancementFeature;
    final theme = Theme.of(context);
    return Column(
      key: const Key('item-enhancements'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (feature != null || c.itemEnhancements.isNotEmpty) ...[
          SectionHeader.flush(l.itemEnhancementsTitle),
          if (feature != null)
            Text(
              l.itemEnhancementsLimit(feature.featureName, feature.maxPerItem),
              key: const Key('item-enhancement-feature'),
              style: theme.textTheme.bodySmall,
            ),
          for (final e in c.itemEnhancements)
            EnhancedItemTile(
              enhancement: e,
              onEdit: feature != null && canEdit
                  ? () => _edit(context, ref, e.itemId, e.itemName, null, {
                      for (final o in e.options) o.index,
                    })
                  : null,
            ),
          if (feature != null && canEdit)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('item-enhance'),
                onPressed: () => _pickItem(context, ref),
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: Text(l.itemEnhancementsEnhance),
              ),
            ),
        ],
        if (c.grafts.isNotEmpty) ...[
          SectionHeader.flush(l.itemEnhancementsGrafts),
          Wrap(
            key: const Key('grafts'),
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final g in c.grafts)
                Chip(
                  key: Key('graft-${g.itemId}'),
                  avatar: Icon(g.equipped ? Icons.check_circle : Icons.circle_outlined, size: 18),
                  label: Text(
                    l.itemEnhancementsGraft(g.name, g.slot, g.equipped ? 'equipped' : 'free'),
                  ),
                ),
            ],
          ),
          Text(l.itemEnhancementsGraftRule, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }

  Future<void> _pickItem(BuildContext context, WidgetRef ref) async {
    final l = context.l5e;
    final List<CharacterItem> items;
    try {
      items = [
        for (final i in (await ref.read(inventoryRepositoryProvider).get(character.id)).items)
          if (enhanceableKind(i) != null) i,
      ];
    } catch (error) {
      if (context.mounted) showCombatMessage(context, describeCombatError(error));
      return;
    }
    if (!context.mounted) return;
    if (items.isEmpty) {
      showCombatMessage(context, l.itemEnhancementsNothing);
      return;
    }
    final item = await showDialog<CharacterItem>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l.itemEnhancementsWhich),
        children: [
          for (final i in items)
            SimpleDialogOption(
              key: Key('enhance-item-${i.id}'),
              onPressed: () => Navigator.of(dialogContext).pop(i),
              child: Text(i.effective.name),
            ),
        ],
      ),
    );
    if (item == null || !context.mounted) return;
    final current = character.itemEnhancements.where((e) => e.itemId == item.id).firstOrNull;
    await _edit(context, ref, item.id, item.effective.name, enhanceableKind(item), {
      for (final o in current?.options ?? const <AppliedEnhancement>[]) o.index,
    });
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    String itemId,
    String itemName,
    String? kind,
    Set<String> current,
  ) async {
    final l = context.l5e;
    final feature = character.itemEnhancementFeature;
    if (feature == null) return;
    final options = await showDialog<List<String>>(
      context: context,
      builder: (_) =>
          ItemEnhancementDialog(feature: feature, itemName: itemName, kind: kind, initial: current),
    );
    if (options == null || !context.mounted) return;
    SheetSaveResult? result;
    final done = await runCombat(context, () async {
      result = await ref
          .read(dnd5eCharacterControllerProvider(character.id).notifier)
          .setItemEnhancements(itemId, options);
    });
    if (!done || !context.mounted) return;
    ref.invalidate(inventoryControllerProvider(character.id));
    showCombatMessage(context, switch (result) {
      PendingApproval() => l.itemEnhancementsSentToDm,
      _ => l.itemEnhancementsSaved(itemName),
    });
  }
}
