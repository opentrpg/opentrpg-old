import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/ui/search_filter_bar.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class StashItemsList extends StatefulWidget {
  const StashItemsList({
    super.key,
    required this.system,
    required this.items,
    required this.tileOf,
  });

  static const searchFrom = 6;

  final GameSystemUi system;
  final List<StashItem> items;
  final Widget Function(StashItem item) tileOf;

  @override
  State<StashItemsList> createState() => _StashItemsListState();
}

class _StashItemsListState extends State<StashItemsList> {
  ListQuery _query = const ListQuery();

  String _textOf(StashItem item) =>
      [item.item.name, widget.system.itemCategoryLabel(item.item.category), ?item.notes].join('\n');

  List<ListFilter<StashItem>> _filters() {
    final system = widget.system;
    final categories = {for (final i in widget.items) i.item.category}.toList()
      ..sort(
        (a, b) => system
            .itemCategoryLabel(a, plural: true)
            .compareTo(system.itemCategoryLabel(b, plural: true)),
      );
    if (categories.length < 2) return const [];
    return [
      for (final category in categories)
        ListFilter(
          id: 'category-$category',
          label: system.itemCategoryLabel(category, plural: true),
          matches: (i) => i.item.category == category,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filters = _filters();
    final shown = applyListQuery(widget.items, _query, textOf: _textOf, filters: filters);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchFilterBar<StashItem>(
          keyPrefix: 'stash',
          items: widget.items,
          textOf: _textOf,
          filters: filters,
          query: _query,
          showSearch: widget.items.length >= StashItemsList.searchFrom,
          hintText: context.l10n.sessionStashSearch,
          padding: const EdgeInsets.only(top: 8),
          onChanged: (query) => setState(() => _query = query),
        ),
        if (shown.isEmpty)
          Padding(
            key: const Key('stash-no-match'),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(context.l10n.sessionStashNoMatch),
          ),
        for (final item in shown) widget.tileOf(item),
      ],
    );
  }
}
