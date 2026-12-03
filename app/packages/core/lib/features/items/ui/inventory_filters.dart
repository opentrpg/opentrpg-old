import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/search_filter_bar.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

String inventorySearchText(CharacterItem item, GameSystemUi system) => [
  item.effective.name,
  ?item.templateName,
  system.itemCategoryLabel(item.effective.category),
  ?item.notes,
].join('\n');

List<ListFilter<CharacterItem>> inventoryFilters(
  CoreLocalizations l,
  GameSystemUi system,
  List<CharacterItem> items,
) {
  final categories = {for (final item in items) item.effective.category}.toList()
    ..sort(
      (a, b) => system
          .itemCategoryLabel(a, plural: true)
          .compareTo(system.itemCategoryLabel(b, plural: true)),
    );
  return [
    if (items.any((i) => i.equipped))
      ListFilter(id: 'equipped', label: l.inventoryGroupEquipped, matches: (i) => i.equipped),
    for (final category in categories)
      ListFilter(
        id: 'category-$category',
        label: system.itemCategoryLabel(category, plural: true),
        matches: (i) => i.effective.category == category,
      ),
  ];
}
