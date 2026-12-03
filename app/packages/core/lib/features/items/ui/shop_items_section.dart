import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/search_filter_bar.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

String shopSearchText(ShopItem item, GameSystemUi system) => [
  item.effective.name,
  system.itemCategoryLabel(item.effective.category),
].join('\n');

List<ListFilter<ShopItem>> shopFilters(
  CoreLocalizations l,
  GameSystemUi system,
  List<ShopItem> items,
  int? money,
) {
  final categories =
      {for (final item in items) item.effective.category}.toList()..sort(
        (a, b) => system
            .itemCategoryLabel(a, plural: true)
            .compareTo(system.itemCategoryLabel(b, plural: true)),
      );
  return [
    if (money != null)
      ListFilter(
        id: 'affordable',
        label: l.shopFilterAffordable,
        matches: (i) => i.price <= money,
      ),
    if (categories.length > 1)
      for (final category in categories)
        ListFilter(
          id: 'category-$category',
          label: system.itemCategoryLabel(category, plural: true),
          matches: (i) => i.effective.category == category,
        ),
  ];
}

class ShopItemsSection extends StatefulWidget {
  const ShopItemsSection({
    super.key,
    required this.items,
    required this.tileOf,
    required this.system,
    required this.money,
  });

  final List<ShopItem> items;
  final Widget Function(ShopItem item) tileOf;
  final GameSystemUi system;
  final int? money;

  @override
  State<ShopItemsSection> createState() => _ShopItemsSectionState();
}

class _ShopItemsSectionState extends State<ShopItemsSection> {
  ListQuery _query = const ListQuery();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String textOf(ShopItem item) => shopSearchText(item, widget.system);
    final filters = shopFilters(l, widget.system, widget.items, widget.money);
    final shown = applyListQuery(
      widget.items,
      _query,
      textOf: textOf,
      filters: filters,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchFilterBar<ShopItem>(
          keyPrefix: 'shop',
          items: widget.items,
          textOf: textOf,
          filters: filters,
          query: _query,
          hintText: l.inventorySearchHint(widget.items.length),
          onChanged: (query) => setState(() => _query = query),
        ),
        if (shown.isEmpty)
          Padding(
            key: const Key('shop-no-match'),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l.inventoryNoMatch, textAlign: TextAlign.center),
          ),
        for (final item in shown) widget.tileOf(item),
      ],
    );
  }
}
