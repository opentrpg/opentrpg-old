import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/source_chip.dart';
import '../data/models.dart' show ItemSummary;
import '../../../core/theme/row_icon.dart';

class ItemResultTile extends StatelessWidget {
  const ItemResultTile({
    super.key,
    required this.item,
    required this.system,
    required this.selected,
    required this.showFilters,
    required this.trailingBuilder,
    required this.onSelected,
  });

  final ItemSummary item;
  final GameSystemUi system;
  final bool selected;
  final bool showFilters;
  final Widget? Function(BuildContext context, ItemSummary item)? trailingBuilder;
  final ValueChanged<ItemSummary> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('item-${item.id}'),
      selected: selected,
      leading: RowIcon(system.itemCategoryIcon(item.category, subcategory: item.subcategory)),
      title: NameWithSource(
        system.itemDisplayName(item.name, index: item.index, raw: item.raw),
        item.source,
      ),
      subtitle: Text(
        [
          if (item.category case final category?) system.itemCategoryLabel(category),
          if (showFilters && (item.subcategory ?? '').isNotEmpty)
            system.itemSubcategoryLabel(item.subcategory!),
          ...system.itemSummaryFacts(item),
          if (!showFilters)
            if (item.cost case final cost?) system.formatPrice(cost),
        ].where((e) => e.isNotEmpty).join(' · '),
      ),
      trailing: showFilters
          ? _Price(
              key: Key('item-price-${item.id}'),
              text: item.cost == null ? '—' : system.formatPrice(item.cost!),
              selected: selected,
            )
          : selected
          ? const Icon(Icons.check_circle)
          : trailingBuilder?.call(context, item),
      onTap: () => onSelected(item),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({super.key, required this.text, required this.selected});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (selected) ...[const SizedBox(width: 8), const Icon(Icons.check_circle)],
      ],
    );
  }
}
