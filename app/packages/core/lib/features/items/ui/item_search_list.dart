import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/infinite_scroll_list.dart';
import '../../../l10n/core_l10n.dart';
import '../../systems/data/system_items_provider.dart';
import '../data/campaign_items_repository.dart';
import '../data/items_controllers.dart';
import '../data/models.dart' show ItemSummary;
import 'item_feedback.dart';
import 'item_filter_rows.dart';
import 'item_labels.dart';
import 'item_result_tile.dart';

export 'template_picker_page.dart';

const _searchDebounce = Duration(milliseconds: 350);

class ItemSearchList extends ConsumerStatefulWidget {
  const ItemSearchList({
    super.key,
    required this.campaignId,
    required this.onSelected,
    this.selectedId,
    this.initialSource = ItemSource.all,
    this.showSourceFilter = true,
    this.trailingBuilder,
    this.showFilters = false,
  });

  final String campaignId;
  final ValueChanged<ItemSummary> onSelected;
  final String? selectedId;
  final ItemSource initialSource;
  final bool showSourceFilter;
  final bool showFilters;

  final Widget? Function(BuildContext context, ItemSummary item)? trailingBuilder;

  @override
  ConsumerState<ItemSearchList> createState() => _ItemSearchListState();
}

class _ItemSearchListState extends ConsumerState<ItemSearchList> {
  Timer? _debounce;
  String _search = '';
  late ItemSource _source = widget.initialSource;

  ItemFilterSelection _selection = (category: null, subcategory: null, filters: const {});
  bool _byPrice = false;

  final _searchField = TextEditingController();

  bool get _filtered =>
      _selection.category != null ||
      _selection.subcategory != null ||
      _selection.filters.isNotEmpty ||
      _byPrice ||
      _search.isNotEmpty;

  void _clearFilters() {
    _debounce?.cancel();
    _searchField.clear();
    setState(() {
      _selection = (category: null, subcategory: null, filters: const {});
      _byPrice = false;
      _search = '';
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchField.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () {
      if (mounted) setState(() => _search = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final CampaignItemsKey key = (
      campaignId: widget.campaignId,
      source: _source,
      search: _search,
      category: _selection.category,
      filters: _selection.filters,
      subcategory: _selection.subcategory,
      sort: _byPrice ? 'price' : null,
    );
    final items = ref.watch(campaignItemsControllerProvider(key));
    final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            key: const Key('item-search'),
            controller: _searchField,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.l10n.itemSearchHint,
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
        ),
        if (widget.showSourceFilter)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SegmentedButton<ItemSource>(
              key: const Key('item-source'),
              showSelectedIcon: false,
              segments: [
                for (final s in ItemSource.values)
                  ButtonSegment(value: s, label: Text(itemSourceLabel(context.l10n, s, system))),
              ],
              selected: {_source},
              onSelectionChanged: (value) => setState(() => _source = value.first),
            ),
          ),
        if (widget.showFilters)
          ...itemFilterRows(
            context,
            system: system,
            items: ref.watch(campaignSystemItemsProvider(widget.campaignId)),
            total: items.value?.total,
            selection: _selection,
            byPrice: _byPrice,
            filtered: _filtered,
            onSelection: (value) => setState(() => _selection = value),
            onByPrice: (value) => setState(() => _byPrice = value),
            onClear: _clearFilters,
          ),
        Expanded(
          child: items.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ItemsErrorView(
              error: error,
              onRetry: () => ref.invalidate(campaignItemsControllerProvider(key)),
            ),
            data: (page) => page.items.isEmpty
                ? Center(child: Text(context.l10n.itemSearchNoResults))
                : InfiniteScrollList(
                    listKey: const Key('item-results'),
                    itemCount: page.items.length,
                    hasMore: page.hasMore,
                    onLoadMore: () =>
                        ref.read(campaignItemsControllerProvider(key).notifier).loadMore(),
                    describeError: describeItemError,
                    itemBuilder: (context, index) => ItemResultTile(
                      item: page.items[index],
                      system: system,
                      selected: page.items[index].id == widget.selectedId,
                      showFilters: widget.showFilters,
                      trailingBuilder: widget.trailingBuilder,
                      onSelected: widget.onSelected,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
