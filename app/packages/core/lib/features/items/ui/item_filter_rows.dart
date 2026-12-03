import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../systems/domain/system_items.dart';

typedef ItemFilterSelection = ({
  String? category,
  String? subcategory,
  Map<String, String> filters,
});

List<Widget> itemFilterRows(
  BuildContext context, {
  required GameSystemUi system,
  required SystemItems items,
  required int? total,
  required ItemFilterSelection selection,
  required bool byPrice,
  required bool filtered,
  required ValueChanged<ItemFilterSelection> onSelection,
  required ValueChanged<bool> onByPrice,
  required VoidCallback onClear,
}) {
  final l = context.l10n;
  final theme = Theme.of(context);
  final (:category, :subcategory, :filters) = selection;
  final toggled = items.toggles.any((f) => filters[f.key] == f.values.single.key);
  final subcategories = category == null && !toggled
      ? const <ItemSubcategoryFilter>[]
      : system.itemSubcategoryFilters(category);
  final choices = items.toggles.isEmpty || toggled ? items.choices : const <SystemItemFilter>[];
  Widget row(String key, String label, List<Widget> chips) => SingleChildScrollView(
    key: Key(key),
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    child: Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        for (final chip in chips) Padding(padding: const EdgeInsets.only(right: 6), child: chip),
      ],
    ),
  );
  ChoiceChip chip(String key, String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(key: Key(key), label: Text(label), selected: selected, onSelected: (_) => onTap());
  void select(String? category, Map<String, String> filters, [String? subcategory]) =>
      onSelection((category: category, subcategory: subcategory, filters: filters));
  return [
    row('item-filter-categories', l.itemFilterCategory, [
      for (final c in items.categories)
        chip(
          'item-category-${c.key}',
          system.itemCategoryLabel(c.key, plural: true),
          category == c.key,
          () {
            select(category == c.key ? null : c.key, const {});
          },
        ),
      for (final f in items.toggles)
        if (filters[f.key] == f.values.single.key)
          chip('item-category-${f.key}', f.label, true, () => select(null, const {}))
        else
          chip(
            'item-category-${f.key}',
            f.label,
            false,
            () => select(null, {f.key: f.values.single.key}),
          ),
    ]),
    if (subcategories.isNotEmpty)
      row('item-filter-subcategories', l.itemFilterType, [
        for (final s in subcategories)
          chip('item-subcategory-${s.prefix}', s.label, subcategory == s.prefix, () {
            select(category, filters, subcategory == s.prefix ? null : s.prefix);
          }),
      ]),
    for (final f in choices)
      row('item-filter-${f.key}', f.label, [
        for (final v in f.values)
          chip('item-${f.key}-${v.key}', v.label, filters[f.key] == v.key, () {
            final next = {...filters}..remove(f.key);
            if (filters[f.key] != v.key) next[f.key] = v.key;
            select(category, next, subcategory);
          }),
      ]),
    row('item-filter-sort', l.itemFilterSort, [
      chip('item-sort-name', l.itemFilterName, !byPrice, () => onByPrice(false)),
      chip('item-sort-price', l.itemFilterPrice, byPrice, () => onByPrice(true)),
    ]),
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              total == null ? '' : l.itemFilterCount(total),
              key: const Key('item-results-count'),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          TextButton(
            key: const Key('item-filters-clear'),
            onPressed: filtered ? onClear : null,
            child: Text(l.itemFilterClear),
          ),
        ],
      ),
    ),
  ];
}
