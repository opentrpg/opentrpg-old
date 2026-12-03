import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/catalog_repository.dart';
import 'catalog_detail_links.dart';
import 'condition_sheet.dart';

Future<void> openDnd5eCatalogLink(BuildContext context, String type, String index) async {
  CatalogRepository repository() =>
      ProviderScope.containerOf(context, listen: false).read(catalogRepositoryProvider);
  switch (type) {
    case 'spell':
      return openSpellDetail(context, index);
    case 'class':
      return openClassDetail(context, index);
    case 'race':
      return openRaceDetail(context, index);
    case 'feature':
      return openFeatureDetail(context, index);
    case 'creature':
      return openBeastDetail(context, index);
    case 'rule':
      return openRuleDetail(context, index);
    case 'feat' || 'option':
      return openOptionDetail(context, index);
    case 'condition':
      final conditions = await repository().conditions();
      final condition = conditions.where((c) => c.index == index).firstOrNull;
      if (condition != null && context.mounted) await showConditionSheet(context, condition);
    case 'background':
      final backgrounds = await repository().backgrounds();
      final background = backgrounds.where((b) => b.index == index).firstOrNull;
      if (background != null && context.mounted) await openBackgroundDetail(context, background);
    case 'item':
      final page = await repository().items(search: index, alsoIndexes: [index]);
      final item = page.items.where((i) => i.index == index).firstOrNull;
      if (item != null && context.mounted) await openItemDetail(context, item.id);
  }
}
