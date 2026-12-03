import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/catalog/compendium_search.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import 'compendium_page_parts.dart';
import 'compendium_scope_bar.dart';
import '../../../core/theme/icon_label.dart';

const searchDebounce = Duration(milliseconds: 300);

class CompendiumPage extends ConsumerStatefulWidget {
  const CompendiumPage({super.key, this.campaignId});

  final String? campaignId;

  @override
  ConsumerState<CompendiumPage> createState() => _CompendiumPageState();
}

class _CompendiumPageState extends ConsumerState<CompendiumPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      ref.read(compendiumSearchProvider(widget.campaignId).notifier).set(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    ref.read(compendiumSearchProvider(widget.campaignId).notifier).set('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final campaignId = widget.campaignId;
    final system = campaignId == null
        ? ref.watch(defaultGameSystemUiProvider)
        : ref.watch(campaignSystemUiProvider(campaignId));
    ref.watch(compendiumSearchProvider(campaignId));
    ref.watch(compendiumFilterProvider(campaignId));
    final tabs = system.compendiumTabs();
    final l10n = context.l10n;
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            key: const Key('compendium-search'),
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.compendiumSearchHint,
              border: InputBorder.none,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('compendium-search-clear'),
                      tooltip: l10n.compendiumSearchClear,
                      icon: const Icon(Icons.close),
                      onPressed: _clearSearch,
                    ),
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final tab in tabs) IconTab(key: tab.tabKey, icon: tab.icon, text: tab.label),
            ],
          ),
        ),
        body: Column(
          children: [
            OfflineBanner(scopes: [staleTree('/api/v1/systems/${system.id}/catalog')]),
            CompendiumScopeBar(campaignId: campaignId),
            Expanded(
              child: CompendiumScope(
                campaignId: campaignId,
                child: TabBarView(
                  children: [
                    for (final tab in tabs)
                      CompendiumKeepAlive(child: Builder(builder: tab.builder)),
                  ],
                ),
              ),
            ),
            if (system.attributions.isNotEmpty)
              CompendiumAttributionFooter(credit: system.attributions.first),
          ],
        ),
      ),
    );
  }
}
