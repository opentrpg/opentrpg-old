import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';

class ShopCatalogFilterBar extends StatelessWidget {
  const ShopCatalogFilterBar({
    super.key,
    required this.filters,
    required this.filter,
    required this.onChanged,
  });

  final List<ShopCatalogFilter> filters;
  final ShopCatalogFilter? filter;
  final ValueChanged<ShopCatalogFilter?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              key: const Key('shop-catalog-filter-all'),
              label: Text(l.shopCatalogFilterAll),
              selected: filter == null,
              onSelected: (_) => onChanged(null),
            ),
          ),
          for (final f in filters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                key: Key('shop-catalog-filter-${f.id}'),
                label: Text(f.label),
                selected: filter?.id == f.id,
                onSelected: (_) => onChanged(f),
              ),
            ),
        ],
      ),
    );
  }
}

class ShopCatalogSearchField extends StatelessWidget {
  const ShopCatalogSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        key: const Key('shop-catalog-search'),
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: context.l10n.itemSearchHint,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
