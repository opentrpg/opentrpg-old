import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/catalog/compendium_search.dart';

import '../../i18n/glossary.dart';
import 'catalog_filters.dart';
import 'catalog_repository.dart';
import 'models.dart';

abstract class _CompendiumPagedController<T> extends AsyncNotifier<Page<T>> {
  _CompendiumPagedController(this.compendium);

  final String? compendium;

  CatalogRepository get repository => ref.read(catalogRepositoryProvider);

  int _serverPage = 0;
  int _serverTotal = 0;

  Future<Page<T>> fetch(int page, {required String? campaignId});

  void watchFilters();

  String? sourceOf(T item);

  @override
  Future<Page<T>> build() async {
    ref.watch(compendiumSearchProvider(compendium));
    watchFilters();
    final campaignId = ref.watch(compendiumCatalogCampaignProvider(compendium));
    final filter = ref.watch(compendiumFilterProvider(compendium));
    watchCatalogScope(ref, campaignId);
    _serverPage = 0;
    _serverTotal = 0;
    return _loadMatching(const [], filter, campaignId);
  }

  Future<Page<T>> _loadMatching(
    List<T> current,
    CompendiumFilter filter,
    String? campaignId,
  ) async {
    final items = [...current];
    final start = items.length;
    do {
      final next = await fetch(_serverPage + 1, campaignId: campaignId);
      _serverPage = next.page;
      _serverTotal = next.total;
      items.addAll(next.items.where((e) => filter.matchesSource(sourceOf(e))));
      if (next.items.isEmpty) break;
    } while (items.length == start && _serverPage * catalogPageSize < _serverTotal);
    final more = _serverPage * catalogPageSize < _serverTotal;
    return Page(
      items: items,
      total: more ? items.length + 1 : items.length,
      page: _serverPage,
      pageSize: catalogPageSize,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    final next = await _loadMatching(
      current.items,
      ref.read(compendiumFilterProvider(compendium)),
      ref.read(compendiumCatalogCampaignProvider(compendium)),
    );
    if (!identical(state.value, current)) return;
    state = AsyncData(next);
  }
}

class SpellsController extends _CompendiumPagedController<SpellSummary> {
  SpellsController(super.compendium);

  @override
  void watchFilters() => ref.watch(spellFiltersProvider(compendium));

  @override
  String? sourceOf(SpellSummary item) => item.source;

  @override
  Future<Page<SpellSummary>> fetch(int page, {required String? campaignId}) {
    final filters = ref.read(spellFiltersProvider(compendium));
    return repository.spells(
      search: ref.read(compendiumSearchProvider(compendium)),
      level: filters.level,
      classIndex: filters.classIndex,
      tag: filters.tag,
      page: page,
      pageSize: catalogPageSize,
      campaignId: campaignId,
    );
  }
}

final spellsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<SpellsController, Page<SpellSummary>, String?>(
      SpellsController.new,
      retry: catalogNoRetry,
    );

class ItemsController extends _CompendiumPagedController<ItemSummary> {
  ItemsController(super.compendium);

  @override
  void watchFilters() {
    ref.watch(itemCategoryFilterProvider(compendium));
    ref.watch(itemGroupFilterProvider(compendium));
  }

  @override
  String? sourceOf(ItemSummary item) => item.source;

  @override
  Future<Page<ItemSummary>> fetch(int page, {required String? campaignId}) {
    final search = ref.read(compendiumSearchProvider(compendium));
    return repository.items(
      search: search,
      alsoIndexes: glossaryIndexesMatching(GlossaryGroup.items, search),
      category: ref.read(itemCategoryFilterProvider(compendium)),
      group: ref.read(itemGroupFilterProvider(compendium)),
      page: page,
      pageSize: catalogPageSize,
      campaignId: campaignId,
    );
  }
}

final itemsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ItemsController, Page<ItemSummary>, String?>(
      ItemsController.new,
      retry: catalogNoRetry,
    );
