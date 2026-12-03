import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/catalog_models.dart' show Page;
import '../../../core/network/api_error.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaign_items_repository.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import 'item_feedback.dart';
import 'shop_catalog_bars.dart';
import 'shop_catalog_filter_bar.dart';
import 'shop_catalog_list.dart';

class ShopCatalogAddPage extends ConsumerStatefulWidget {
  const ShopCatalogAddPage({super.key, required this.campaignId, required this.shopId});

  final String campaignId;
  final String shopId;

  @override
  ConsumerState<ShopCatalogAddPage> createState() => _ShopCatalogAddPageState();
}

class _ShopCatalogAddPageState extends ConsumerState<ShopCatalogAddPage> {
  static const _debounceTime = Duration(milliseconds: 350);

  final _selected = <String, CatalogSelection>{};
  Timer? _debounce;
  String _search = '';
  ShopCatalogFilter? _filter;

  List<ItemSummary> _items = [];
  int _page = 0;
  bool _hasMore = false;
  bool _loading = true;
  Object? _error;
  int _generation = 0;
  bool _busy = false;

  CampaignItemsRepository get _repository => ref.read(campaignItemsRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<Page<ItemSummary>> _fetch(int page) => _repository.list(
    widget.campaignId,
    search: _search,
    category: _filter?.category,
    subcategory: _filter?.subcategory,
    page: page,
    pageSize: itemsPageSize,
  );

  Future<void> _reload() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _fetch(1);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items = result.items;
        _page = 1;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final generation = _generation;
    final result = await _fetch(_page + 1);
    if (!mounted || generation != _generation) return;
    setState(() {
      _items = [..._items, ...result.items];
      _page++;
      _hasMore = result.hasMore;
    });
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceTime, () {
      if (!mounted) return;
      _search = value.trim();
      _reload();
    });
  }

  void _setFilter(ShopCatalogFilter? filter) {
    if (_filter?.id == filter?.id) return;
    _filter = filter;
    _reload();
  }

  void _toggle(ItemSummary item) => setState(() {
    if (_selected.remove(item.id) == null) _selected[item.id] = CatalogSelection(item, null);
  });

  Future<void> _applyPreset(ShopPreset preset) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final page = await _repository.list(
        widget.campaignId,
        indexes: preset.items.keys.toList(),
        source: ItemSource.catalog,
        pageSize: 200,
      );
      if (!mounted) return;
      setState(() {
        for (final item in page.items) {
          _selected[item.id] = CatalogSelection(item, preset.items[item.index]);
        }
      });
      showAppMessageWith(messenger, l.shopCatalogPresetSelected(preset.label, page.items.length));
    } catch (error) {
      showAppMessageWith(messenger, describeItemError(error));
    }
  }

  Future<void> _submit() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final count = _selected.length;
    final done = await runItemAction(
      context,
      () => ref.read(shopControllerProvider(widget.shopId).notifier).addItemsBulk([
        for (final s in _selected.values) BulkShopItem(templateId: s.item.id, price: s.price),
      ]),
      success: count == 1 ? l.shopItemAdded : l.shopCatalogAddedMany(count),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final count = _selected.length;
    final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
    return Scaffold(
      appBar: shopCatalogAppBar(
        context,
        count: count,
        presets: system.shopPresets,
        onPreset: _applyPreset,
        onClear: () => setState(_selected.clear),
      ),
      body: Column(
        children: [
          ShopCatalogSearchField(onChanged: _onSearch),
          ShopCatalogFilterBar(
            filters: system.shopCatalogFilters,
            filter: _filter,
            onChanged: _setFilter,
          ),
          Expanded(
            child: ShopCatalogList(
              system: system,
              items: _items,
              selected: _selected,
              loading: _loading,
              error: _error,
              hasMore: _hasMore,
              onRetry: _reload,
              onLoadMore: _loadMore,
              onToggle: _toggle,
            ),
          ),
        ],
      ),
      bottomNavigationBar: ShopCatalogSubmitBar(count: count, busy: _busy, onSubmit: _submit),
    );
  }
}
