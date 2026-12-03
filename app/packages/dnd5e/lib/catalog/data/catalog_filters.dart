import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/catalog/catalog_sources.dart';

const catalogPageSize = 50;

Duration? catalogNoRetry(int retryCount, Object error) => null;

class SpellFilters {
  const SpellFilters({this.level, this.classIndex, this.tag});

  final int? level;
  final String? classIndex;

  final String? tag;
}

class SpellFiltersController extends Notifier<SpellFilters> {
  SpellFiltersController(this.compendium);

  final String? compendium;

  @override
  SpellFilters build() => const SpellFilters();

  void setLevel(int? level) =>
      state = SpellFilters(level: level, classIndex: state.classIndex, tag: state.tag);

  void setClass(String? classIndex) =>
      state = SpellFilters(level: state.level, classIndex: classIndex, tag: state.tag);

  void setTag(String? tag) =>
      state = SpellFilters(level: state.level, classIndex: state.classIndex, tag: tag);
}

final spellFiltersProvider = NotifierProvider.autoDispose
    .family<SpellFiltersController, SpellFilters, String?>(SpellFiltersController.new);

class ItemFiltersController extends Notifier<String?> {
  ItemFiltersController(this.compendium);

  final String? compendium;

  @override
  String? build() => null;

  void setCategory(String? category) => state = category;
}

final itemCategoryFilterProvider = NotifierProvider.autoDispose
    .family<ItemFiltersController, String?, String?>(ItemFiltersController.new);

class ItemGroupFilterController extends Notifier<String?> {
  ItemGroupFilterController(this.compendium);

  final String? compendium;

  @override
  String? build() => null;

  void setGroup(String? group) => state = group;
}

final itemGroupFilterProvider = NotifierProvider.autoDispose
    .family<ItemGroupFilterController, String?, String?>(ItemGroupFilterController.new);

void watchCatalogScope(Ref ref, String? campaignId) {
  ref.watch(catalogRevisionProvider);
  if (campaignId != null) ref.watch(campaignCatalogRevisionProvider(campaignId));
}
