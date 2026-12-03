import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';

const itemMagicCategory = 'magic';

List<Widget> itemFilterRows(
  BuildContext context, {
  required GameSystemUi system,
  required int? total,
  required String? category,
  required String? subcategory,
  required String? rarity,
  required bool byPrice,
  required bool filtered,
  required ValueChanged<String?> onCategory,
  required ValueChanged<String?> onSubcategory,
  required ValueChanged<String?> onRarity,
  required ValueChanged<bool> onByPrice,
  required VoidCallback onClear,
}) {
  final l = context.l10n;
  final theme = Theme.of(context);
  final magic = category == itemMagicCategory;
  final subcategories = category == null
      ? const <ItemSubcategoryFilter>[]
      : system.itemSubcategoryFilters(magic ? null : category);
  final rarities = magic ? system.itemRarities : const <({String value, String label})>[];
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
  return [
    row('item-filter-categories', l.itemFilterCategory, [
      for (final value in system.itemCategories)
        chip(
          'item-category-$value',
          system.itemCategoryLabel(value, plural: true),
          category == value,
          () {
            onCategory(category == value ? null : value);
          },
        ),
      if (system.hasMagicItems)
        chip('item-category-magic', l.itemFilterMagic, magic, () {
          onCategory(magic ? null : itemMagicCategory);
        }),
    ]),
    if (subcategories.isNotEmpty)
      row('item-filter-subcategories', l.itemFilterType, [
        for (final s in subcategories)
          chip('item-subcategory-${s.prefix}', s.label, subcategory == s.prefix, () {
            onSubcategory(subcategory == s.prefix ? null : s.prefix);
          }),
      ]),
    if (rarities.isNotEmpty)
      row('item-filter-rarities', l.itemFilterRarity, [
        for (final r in rarities)
          chip('item-rarity-${r.value}', r.label, rarity == r.value, () {
            onRarity(rarity == r.value ? null : r.value);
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
