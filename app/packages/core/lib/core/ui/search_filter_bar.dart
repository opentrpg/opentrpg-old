import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import 'text_fold.dart';

class ListFilter<T> {
  const ListFilter({required this.id, required this.label, required this.matches});

  final String id;
  final String label;
  final bool Function(T item) matches;
}

class ListQuery {
  const ListQuery({this.text = '', this.filterId});

  final String text;
  final String? filterId;

  ListQuery withText(String text) => ListQuery(text: text, filterId: filterId);

  ListQuery withFilter(String? filterId) => ListQuery(text: text, filterId: filterId);
}

List<T> searchList<T>(Iterable<T> items, String text, String Function(T item) textOf) => [
  for (final item in items)
    if (foldedContains(textOf(item), text)) item,
];

List<T> applyListQuery<T>(
  Iterable<T> items,
  ListQuery query, {
  required String Function(T item) textOf,
  List<ListFilter<T>> filters = const [],
}) {
  final found = searchList(items, query.text, textOf);
  final filter = filters.where((f) => f.id == query.filterId).firstOrNull;
  return filter == null
      ? found
      : [
          for (final item in found)
            if (filter.matches(item)) item,
        ];
}

class SearchFilterBar<T> extends StatelessWidget {
  const SearchFilterBar({
    super.key,
    required this.keyPrefix,
    required this.items,
    required this.textOf,
    required this.query,
    required this.onChanged,
    this.filters = const [],
    this.hintText,
    this.showSearch = true,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 4),
  });

  final String keyPrefix;
  final List<T> items;
  final String Function(T item) textOf;
  final ListQuery query;
  final ValueChanged<ListQuery> onChanged;
  final List<ListFilter<T>> filters;
  final String? hintText;
  final bool showSearch;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final found = searchList(items, query.text, textOf);
    final selected = filters.any((f) => f.id == query.filterId) ? query.filterId : null;
    Widget chip(String id, String label, int count, String? filterId) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        key: Key('$keyPrefix-filter-$id'),
        label: Text(l.listFilterChip(label, count)),
        selected: selected == filterId,
        onSelected: (_) => onChanged(query.withFilter(selected == filterId ? null : filterId)),
      ),
    );
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSearch)
            TextField(
              key: Key('$keyPrefix-search'),
              onChanged: (text) => onChanged(query.withText(text)),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: hintText ?? l.listSearchHint(items.length),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          if (filters.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: showSearch ? 8 : 0),
              child: SingleChildScrollView(
                key: Key('$keyPrefix-filters'),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    chip('all', l.listFilterAll, found.length, null),
                    for (final f in filters)
                      chip(f.id, f.label, found.where(f.matches).length, f.id),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
