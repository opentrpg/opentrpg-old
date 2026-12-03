import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/infinite_scroll_list.dart';

import '../../i18n/glossary.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart';
import 'detail_widgets.dart';

class CompendiumFilterBar extends StatelessWidget {
  const CompendiumFilterBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

const compendiumFilterDecoration = InputDecoration(
  isDense: true,
  border: OutlineInputBorder(),
  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
);

(String?, String?) compendiumScopeOf(BuildContext context, WidgetRef ref) {
  final page = CompendiumScope.of(context);
  return (page, ref.watch(compendiumCatalogCampaignProvider(page)));
}

class CompendiumPagedList<T> extends StatelessWidget {
  const CompendiumPagedList({
    super.key,
    required this.listKey,
    required this.value,
    required this.onRetry,
    required this.loadMore,
    required this.itemBuilder,
    required this.emptyText,
  });

  final Key listKey;
  final AsyncValue<Page<T>> value;
  final VoidCallback onRetry;
  final Future<void> Function() loadMore;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => CatalogErrorView(error: error, onRetry: onRetry),
      data: (page) {
        if (page.items.isEmpty) {
          return Center(child: Text(emptyText));
        }
        return Column(
          children: [
            if (value.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: InfiniteScrollList(
                listKey: listKey,
                itemCount: page.items.length,
                hasMore: page.hasMore && !value.isLoading,
                onLoadMore: loadMore,
                itemBuilder: (context, i) => itemBuilder(context, page.items[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

bool _matches(String name, String search) => matchesAnyName([name], search);

class CompendiumLocalList<T> extends ConsumerWidget {
  const CompendiumLocalList({
    super.key,
    required this.value,
    required this.onRetry,
    this.nameOf,
    required this.sourceOf,
    required this.itemBuilder,
    required this.emptyText,
  });

  final AsyncValue<List<T>> value;
  final VoidCallback onRetry;
  final String Function(T item)? nameOf;
  final String? Function(T item) sourceOf;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = CompendiumScope.of(context);
    final search = ref.watch(compendiumSearchProvider(page));
    final filter = ref.watch(compendiumFilterProvider(page));
    final name = nameOf;
    return CatalogAsyncBody<List<T>>(
      value: value,
      onRetry: onRetry,
      builder: (all) {
        final items = [
          for (final e in all)
            if ((name == null || _matches(name(e), search)) && filter.matchesSource(sourceOf(e))) e,
        ];
        if (items.isEmpty) return Center(child: Text(emptyText));
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => itemBuilder(context, items[i]),
        );
      },
    );
  }
}
