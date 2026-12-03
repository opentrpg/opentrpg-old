import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/catalog_models.dart' show Page;
import '../../../core/systems/system_registry.dart';
import 'campaign_items_repository.dart';
import 'models.dart';
import 'controller_common.dart';

typedef CampaignItemsKey = ({
  String campaignId,
  ItemSource source,
  String search,
  String? category,
  bool magic,
  String? rarity,
  String? subcategory,
  String? sort,
});

CampaignItemsKey campaignItemsKey(
  String campaignId, {
  ItemSource source = ItemSource.all,
  String search = '',
}) => (
  campaignId: campaignId,
  source: source,
  search: search,
  category: null,
  magic: false,
  rarity: null,
  subcategory: null,
  sort: null,
);

class CampaignItemsController extends AsyncNotifier<Page<ItemSummary>> {
  CampaignItemsController(this.key);

  final CampaignItemsKey key;

  CampaignItemsRepository get _repository => ref.read(campaignItemsRepositoryProvider);

  List<String> get _alsoIndexes =>
      ref.read(campaignSystemUiProvider(key.campaignId)).itemSearchIndexes(key.search);

  @override
  Future<Page<ItemSummary>> build() => _page(1);

  Future<Page<ItemSummary>> _page(int page) => _repository.list(
    key.campaignId,
    search: key.search,
    alsoIndexes: _alsoIndexes,
    source: key.source,
    category: key.category,
    magic: key.magic,
    rarity: key.rarity,
    subcategory: key.subcategory,
    sort: key.sort,
    page: page,
    pageSize: itemsPageSize,
  );

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    final next = await _page(current.page + 1);
    if (!identical(state.value, current)) return;
    state = AsyncData(
      next.copyWith(items: [...current.items, ...next.items], page: current.page + 1),
    );
  }
}

final campaignItemsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignItemsController, Page<ItemSummary>, CampaignItemsKey>(
      CampaignItemsController.new,
      retry: noRetry,
    );

class HomebrewActions {
  HomebrewActions(this._ref);

  final Ref _ref;

  CampaignItemsRepository get _repository => _ref.read(campaignItemsRepositoryProvider);

  Future<ItemSummary> create(String campaignId, Map<String, dynamic> template) async {
    final created = await _repository.create(campaignId, template);
    _ref.invalidate(campaignItemsControllerProvider);
    return created;
  }

  Future<ItemSummary> update(
    String campaignId,
    String templateId,
    Map<String, dynamic> template,
  ) async {
    final updated = await _repository.update(campaignId, templateId, template);
    _ref.invalidate(campaignItemsControllerProvider);
    _ref.read(campaignSystemUiProvider(campaignId)).onItemTemplateChanged(_ref, templateId);
    return updated;
  }

  Future<void> delete(String campaignId, String templateId) async {
    await _repository.delete(campaignId, templateId);
    _ref.invalidate(campaignItemsControllerProvider);
  }
}

final homebrewActionsProvider = Provider<HomebrewActions>(HomebrewActions.new);
