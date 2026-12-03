import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show CharacterDetail;
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/detail_widgets.dart' show sheetListBottomPadding;
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../core/ui/search_filter_bar.dart';
import '../../../l10n/core_l10n.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../domain/items_format.dart';
import 'add_item_page.dart';
import 'item_feedback.dart';
import 'inventory_filters.dart';
import 'inventory_item_tile.dart';
import 'inventory_summary_card.dart';
import 'item_labels.dart';
import 'money_dialog.dart';

class InventoryTab extends ConsumerWidget {
  const InventoryTab({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryControllerProvider(character.id));
    return inventory.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ItemsErrorView(
        error: error,
        onRetry: () => ref.invalidate(inventoryControllerProvider(character.id)),
      ),
      data: (data) => _InventoryView(character: character, inventory: data),
    );
  }
}

class _InventoryView extends ConsumerStatefulWidget {
  const _InventoryView({required this.character, required this.inventory});

  final CharacterDetail character;
  final Inventory inventory;

  @override
  ConsumerState<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends ConsumerState<_InventoryView> {
  ListQuery _query = const ListQuery();

  CharacterDetail get character => widget.character;

  Inventory get inventory => widget.inventory;

  InventoryController _controller() => ref.read(inventoryControllerProvider(character.id).notifier);

  Future<void> _editMoney(BuildContext context) async {
    final change = await showDialog<({int delta, String reason})>(
      context: context,
      builder: (_) => MoneyDialog(
        system: ref.read(campaignSystemUiProvider(character.campaignId)),
        money: inventory.money,
      ),
    );
    if (change == null || !context.mounted) return;
    await runWrite(
      context,
      () => _controller().adjustMoney(delta: change.delta, reason: change.reason),
      applied: context.l10n.inventoryMoneyUpdated,
      gm: ref.readGm(context, character.campaignId),
    );
  }

  Future<void> _add(BuildContext context) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => AddItemPage(characterId: character.id, campaignId: character.campaignId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final system = ref.watch(campaignSystemUiProvider(character.campaignId));
    String textOf(CharacterItem item) => inventorySearchText(item, system);
    final filters = inventoryFilters(l, system, inventory.items);
    final shown = applyListQuery(inventory.items, _query, textOf: textOf, filters: filters);
    final grouped = <InventoryGroup, List<CharacterItem>>{};
    for (final item in shown) {
      grouped.putIfAbsent(groupOf(item), () => []).add(item);
    }
    final capacity = system.inventoryLimits(inventory).carryCapacity;
    final overweight = capacity != null && capacity > 0 && inventory.totalWeight > capacity;
    final addButton = OfflineAware(
      builder: (context, canWrite) => FilledButton.tonalIcon(
        key: const Key('inventory-add'),
        style: tonalButtonStyle(context),
        onPressed: !canWrite ? null : () => _add(context),
        icon: const Icon(Icons.add),
        label: Text(l.inventoryAdd),
      ),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, sheetListBottomPadding(context)),
      children: [
        InventorySummaryCard(
          system: system,
          inventory: inventory,
          overweight: overweight,
          onEditMoney: () => _editMoney(context),
        ),
        const SizedBox(height: 8),
        if (inventory.items.isEmpty)
          EmptyState(
            key: const Key('inventory-empty'),
            icon: AppIcons.backpack,
            title: l.inventoryEmptyTitle,
            message: l.inventoryEmptyMessage(system.gameMasterTerm(context).short),
            actions: [addButton],
          )
        else
          Align(alignment: Alignment.centerLeft, child: addButton),
        if (inventory.items.isNotEmpty)
          SearchFilterBar<CharacterItem>(
            keyPrefix: 'inventory',
            items: inventory.items,
            textOf: textOf,
            filters: filters,
            query: _query,
            hintText: l.inventorySearchHint(inventory.items.length),
            padding: const EdgeInsets.only(top: 8),
            onChanged: (query) => setState(() => _query = query),
          ),
        if (inventory.items.isNotEmpty && shown.isEmpty)
          Padding(
            key: const Key('inventory-no-match'),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l.inventoryNoMatch, textAlign: TextAlign.center),
          ),
        for (final group in InventoryGroup.values)
          if (grouped[group]?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(
                '${inventoryGroupLabel(l, group)} (${grouped[group]!.length})',
                key: Key('inventory-group-${group.name}'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final item in grouped[group]!) InventoryItemTile(character: character, item: item),
          ],
      ],
    );
  }
}
