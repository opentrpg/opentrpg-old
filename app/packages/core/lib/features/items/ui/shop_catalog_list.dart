import 'package:material_ui/material_ui.dart' hide Page;

import '../../../core/network/api_error.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/infinite_scroll_list.dart';
import '../../../core/ui/source_chip.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import 'item_feedback.dart';
import '../../../core/theme/row_icon.dart';

class CatalogSelection {
  CatalogSelection(this.item, this.price);

  final ItemSummary item;
  final int? price;

  int? get shownPrice => price ?? item.cost;
}

class ShopCatalogList extends StatelessWidget {
  const ShopCatalogList({
    super.key,
    required this.system,
    required this.items,
    required this.selected,
    required this.loading,
    required this.error,
    required this.hasMore,
    required this.onRetry,
    required this.onLoadMore,
    required this.onToggle,
  });

  final GameSystemUi system;
  final List<ItemSummary> items;
  final Map<String, CatalogSelection> selected;
  final bool loading;
  final Object? error;
  final bool hasMore;
  final VoidCallback onRetry;
  final Future<void> Function() onLoadMore;
  final ValueChanged<ItemSummary> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (loading && items.isEmpty) return const Center(child: CircularProgressIndicator());
    if (error != null) return ItemsErrorView(error: error!, onRetry: onRetry);
    if (items.isEmpty) return Center(child: Text(l.itemSearchNoResults));
    return Column(
      children: [
        if (loading) const LinearProgressIndicator(),
        Expanded(
          child: InfiniteScrollList(
            listKey: const Key('shop-catalog-list'),
            itemCount: items.length,
            hasMore: hasMore && !loading,
            onLoadMore: onLoadMore,
            describeError: describeItemError,
            itemBuilder: (context, i) {
              final item = items[i];
              final selection = selected[item.id];
              final price = selection?.shownPrice ?? item.cost;
              return CheckboxListTile(
                key: Key('shop-catalog-item-${item.id}'),
                value: selection != null,
                onChanged: (_) => onToggle(item),
                secondary: RowIcon(
                  system.itemCategoryIcon(item.category, subcategory: item.subcategory),
                ),
                title: NameWithSource(
                  system.itemDisplayName(item.name, index: item.index, raw: item.raw),
                  item.source,
                ),
                subtitle: Text(
                  [
                    system.itemCategoryLabel(item.category ?? ''),
                    ...system.itemSummaryFacts(item),
                    price == null
                        ? l.shopCatalogNoPrice(system.moneyInputUnit)
                        : system.formatPrice(price),
                  ].where((e) => e.isNotEmpty).join(' · '),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
