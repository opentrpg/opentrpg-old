import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;
import 'package:opentrpg_core/core/ui/source_chip.dart' show NameWithSource;
import 'package:opentrpg_core/core/theme/row_icon.dart';

import '../../dnd5e_routes.dart';
import '../../items/item_categories.dart' show itemCategoryIcon;
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart';
import '../domain/catalog_format.dart';
import 'compendium_lists.dart';
import 'detail_widgets.dart';

const _itemGroups = ['simple', 'martial', 'exotic', 'firearm', 'bomb'];

String _itemGroupLabel(Dnd5eLocalizations l, String group) => switch (group) {
  'simple' => l.catalogCompendiumGroupSimple,
  'martial' => l.catalogCompendiumGroupMartial,
  'exotic' => l.catalogCompendiumGroupExotic,
  'firearm' => l.catalogCompendiumGroupFirearm,
  'bomb' => l.catalogCompendiumGroupBomb,
  _ => group,
};

class CompendiumItemsTab extends ConsumerWidget {
  const CompendiumItemsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final page = CompendiumScope.of(context);
    final category = ref.watch(itemCategoryFilterProvider(page));
    final group = ref.watch(itemGroupFilterProvider(page));
    return Column(
      children: [
        CompendiumFilterBar(
          children: [
            DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('filter-item-category'),
              initialValue: category,
              isExpanded: true,
              decoration: compendiumFilterDecoration.copyWith(
                labelText: l.catalogCompendiumCategory,
              ),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l.catalogAllFeminine)),
                for (final entry in itemCategories.entries)
                  DropdownMenuItem<String?>(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: ref.read(itemCategoryFilterProvider(page).notifier).setCategory,
            ),
            DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('filter-item-group'),
              initialValue: group,
              isExpanded: true,
              decoration: compendiumFilterDecoration.copyWith(labelText: l.catalogCompendiumGroup),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l.catalogAllMasculine)),
                for (final entry in _itemGroups)
                  DropdownMenuItem<String?>(value: entry, child: Text(_itemGroupLabel(l, entry))),
              ],
              onChanged: ref.read(itemGroupFilterProvider(page).notifier).setGroup,
            ),
          ],
        ),
        Expanded(
          child: CompendiumPagedList<ItemSummary>(
            listKey: const Key('item-list'),
            value: ref.watch(itemsControllerProvider(page)),
            onRetry: () => ref.invalidate(itemsControllerProvider(page)),
            loadMore: ref.read(itemsControllerProvider(page).notifier).loadMore,
            emptyText: l.catalogCompendiumNoItems,
            itemBuilder: (context, item) => ListTile(
              key: Key('item-${item.id}'),
              leading: RowIcon(itemCategoryIcon(item.category, subcategory: item.subcategory)),
              title: NameWithSource(item.displayName, item.source),
              subtitle: compendiumSubtitle(
                shown: item.displayName,
                original: item.originalName,
                facts: [
                  itemCategoryLabel(item.category),
                  if (item.cost != null) formatCostCp(item.cost),
                  if (item.rarity != null) rarityLabel(l, item.rarity),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Dnd5eRoutes.item(item.id)),
            ),
          ),
        ),
      ],
    );
  }
}
