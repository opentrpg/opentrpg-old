import 'dart:async';

import 'package:flutter/material.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/infinite_scroll_list.dart';
import '../../../core/ui/source_chip.dart';
import '../data/campaign_items_repository.dart';
import '../data/items_controllers.dart';
import '../data/models.dart' show ItemSummary;
import '../domain/items_format.dart';
import 'item_feedback.dart';

const _searchDebounce = Duration(milliseconds: 350);

/// Search box, source filter (all / SRD / campaign) and the matching items of
/// the campaign catalog. [onSelected] fires when a row is tapped.
///
/// With [showFilters] (the template picker) chips that combine: the category
/// (or the magic items, whatever their category), its subcategories, the
/// rarity of the magic items and the order (name or price); the price at the
/// end of each row, how many items match and "Limpiar filtros".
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

  /// Optional widget at the end of each row (for example a menu).
  final Widget? Function(BuildContext context, ItemSummary item)? trailingBuilder;

  @override
  ConsumerState<ItemSearchList> createState() => _ItemSearchListState();
}

class _ItemSearchListState extends ConsumerState<ItemSearchList> {
  Timer? _debounce;
  String _search = '';
  late ItemSource _source = widget.initialSource;

  /// The category chosen (its API name), [_magicCategory] for the magic
  /// items, or null for every category.
  String? _category;
  String? _subcategory;
  String? _rarity;
  bool _byPrice = false;

  static const _magicCategory = 'magic';

  final _searchField = TextEditingController();

  bool get _filtered =>
      _category != null || _subcategory != null || _rarity != null || _byPrice || _search.isNotEmpty;

  void _clearFilters() {
    _debounce?.cancel();
    _searchField.clear();
    setState(() {
      _category = null;
      _subcategory = null;
      _rarity = null;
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
    final magic = _category == _magicCategory;
    final CampaignItemsKey key = (
      campaignId: widget.campaignId,
      source: _source,
      search: _search,
      category: magic ? null : _category,
      magic: magic,
      rarity: magic ? _rarity : null,
      subcategory: _subcategory,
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
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar objeto',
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
                for (final s in ItemSource.values) ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {_source},
              onSelectionChanged: (value) => setState(() => _source = value.first),
            ),
          ),
        if (widget.showFilters) ..._filters(system, items.value?.total),
        Expanded(
          child: items.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ItemsErrorView(
              error: error,
              onRetry: () => ref.invalidate(campaignItemsControllerProvider(key)),
            ),
            data: (page) => page.items.isEmpty
                ? const Center(child: Text('No hay objetos que coincidan.'))
                : InfiniteScrollList(
                    listKey: const Key('item-results'),
                    itemCount: page.items.length,
                    hasMore: page.hasMore,
                    onLoadMore: () =>
                        ref.read(campaignItemsControllerProvider(key).notifier).loadMore(),
                    describeError: describeItemError,
                    itemBuilder: (context, index) {
                      final item = page.items[index];
                      return ListTile(
                        key: Key('item-${item.id}'),
                        selected: item.id == widget.selectedId,
                        title: NameWithSource(
                          system.itemDisplayName(item.name, index: item.index, raw: item.raw),
                          item.source,
                        ),
                        subtitle: Text(
                          [
                            itemCategoryLabel(item.category),
                            if (widget.showFilters && (item.subcategory ?? '').isNotEmpty)
                              system.itemSubcategoryLabel(item.subcategory!),
                            ...system.itemSummaryFacts(item),
                            if (!widget.showFilters)
                              if (item.costCp case final cost?) system.formatPrice(cost),
                          ].where((e) => e.isNotEmpty).join(' · '),
                        ),
                        trailing: widget.showFilters
                            ? _Price(
                                key: Key('item-price-${item.id}'),
                                text: item.costCp == null ? '—' : system.formatPrice(item.costCp!),
                                selected: item.id == widget.selectedId,
                              )
                            : item.id == widget.selectedId
                            ? const Icon(Icons.check_circle)
                            : widget.trailingBuilder?.call(context, item),
                        onTap: () => widget.onSelected(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  /// The rows of chips of [showFilters], and the count with "Limpiar filtros".
  List<Widget> _filters(GameSystemUi system, int? total) {
    final theme = Theme.of(context);
    final magic = _category == _magicCategory;
    final subcategories = _category == null ? const <ItemSubcategoryFilter>[] : system.itemSubcategoryFilters(magic ? null : _category);
    final rarities = magic ? system.itemRarities : const <({String value, String label})>[];
    Widget row(String key, String label, List<Widget> chips) => SingleChildScrollView(
      key: Key(key),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(label, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          for (final chip in chips) Padding(padding: const EdgeInsets.only(right: 6), child: chip),
        ],
      ),
    );
    ChoiceChip chip(String key, String label, bool selected, VoidCallback onTap) => ChoiceChip(
      key: Key(key),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
    return [
      row('item-filter-categories', 'Categoría', [
        for (final MapEntry(key: value, value: label) in itemCategories.entries)
          if (value != 'MagicItem')
            chip('item-category-$value', label, _category == value, () => setState(() {
              _category = _category == value ? null : value;
              _subcategory = null;
              _rarity = null;
            })),
        chip('item-category-magic', 'Mágicos', magic, () => setState(() {
          _category = magic ? null : _magicCategory;
          _subcategory = null;
          _rarity = null;
        })),
      ]),
      if (subcategories.isNotEmpty)
        row('item-filter-subcategories', 'Tipo', [
          for (final s in subcategories)
            chip('item-subcategory-${s.prefix}', s.label, _subcategory == s.prefix, () => setState(() {
              _subcategory = _subcategory == s.prefix ? null : s.prefix;
            })),
        ]),
      if (rarities.isNotEmpty)
        row('item-filter-rarities', 'Rareza', [
          for (final r in rarities)
            chip('item-rarity-${r.value}', r.label, _rarity == r.value, () => setState(() {
              _rarity = _rarity == r.value ? null : r.value;
            })),
        ]),
      row('item-filter-sort', 'Ordenar', [
        chip('item-sort-name', 'Nombre', !_byPrice, () => setState(() => _byPrice = false)),
        chip('item-sort-price', 'Precio', _byPrice, () => setState(() => _byPrice = true)),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                switch (total) {
                  null => '',
                  1 => '1 objeto',
                  final n => '$n objetos',
                },
                key: const Key('item-results-count'),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            TextButton(
              key: const Key('item-filters-clear'),
              onPressed: _filtered ? _clearFilters : null,
              child: const Text('Limpiar filtros'),
            ),
          ],
        ),
      ),
    ];
  }
}

/// The price at the end of a row of the template picker (a check beside it
/// when it is the chosen one).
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
          style: theme.textTheme.titleSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        if (selected) ...[const SizedBox(width: 8), const Icon(Icons.check_circle)],
      ],
    );
  }
}

/// Full-screen picker of a template; pops with the chosen [ItemSummary].
class TemplatePickerPage extends StatelessWidget {
  const TemplatePickerPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Elegir plantilla')),
      body: ItemSearchList(
        campaignId: campaignId,
        showFilters: true,
        onSelected: (item) => Navigator.of(context).pop(item),
      ),
    );
  }
}
