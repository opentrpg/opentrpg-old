import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../core/ui/search_filter_bar.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/lore_controllers.dart';
import '../data/models.dart';

class LoreTab extends ConsumerStatefulWidget {
  const LoreTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  @override
  ConsumerState<LoreTab> createState() => _LoreTabState();
}

class _LoreTabState extends ConsumerState<LoreTab> {
  ListQuery _query = const ListQuery();

  @override
  Widget build(BuildContext context) {
    final campaign = widget.campaign;
    final isDm = campaign.myRole.isAtLeastDm;
    final lore = ref.watch(loreControllerProvider(campaign.id));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isDm
          ? OfflineAwareFab(
              fabKey: const Key('lore-new'),
              onPressed: () => context.push(AppRoutes.loreNew(campaign.id)),
              icon: const Icon(Icons.post_add_outlined),
              label: Text(context.l10n.loreTabNew),
            )
          : null,
      body: lore.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ContentErrorView(
          error: error,
          onRetry: () => ref.invalidate(loreControllerProvider(campaign.id)),
        ),
        data: (entries) {
          final filters = [
            for (final category in LoreCategory.values)
              if (entries.any((e) => e.category == category))
                ListFilter<LoreSummary>(
                  id: category.apiValue,
                  label: category.labelIn(context.l10n),
                  matches: (e) => e.category == category,
                ),
          ];
          final grouped = groupLore(
            applyListQuery(entries, _query, textOf: loreSearchText, filters: filters),
          );
          final titleById = {for (final e in entries) e.id: e.title};
          return RefreshIndicator(
            onRefresh: () => ref.read(loreControllerProvider(campaign.id).notifier).reload(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                SearchFilterBar<LoreSummary>(
                  keyPrefix: 'lore',
                  items: entries,
                  textOf: loreSearchText,
                  filters: filters.length > 1 ? filters : const [],
                  query: _query,
                  hintText: context.l10n.loreTabSearch,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  onChanged: (query) => setState(() => _query = query),
                ),
                if (grouped.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 72),
                    child: Center(
                      child: Text(
                        entries.isEmpty
                            ? (isDm
                                  ? context.l10n.loreTabEmptyDm
                                  : context.l10n.loreTabEmptyPlayer(
                                      ref.watchGm(context, campaign.id),
                                    ))
                            : context.l10n.loreTabNoMatch,
                        key: const Key('lore-empty'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                for (final group in grouped.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      group.key.labelIn(context.l10n),
                      key: Key('lore-group-${group.key.apiValue}'),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                  for (final entry in group.value)
                    _LoreTile(
                      entry: entry,
                      parentTitle: titleById[entry.parentId],
                      showDmBadge: isDm && entry.visibility.isDmOnly,
                      selected: isListDetailSelected(context, entry.id),
                      onTap: () => openListDetail(
                        context,
                        id: entry.id,
                        location: AppRoutes.loreEntry(campaign.id, entry.id),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoreTile extends StatelessWidget {
  const _LoreTile({
    required this.entry,
    required this.parentTitle,
    required this.showDmBadge,
    this.selected = false,
    required this.onTap,
  });

  final LoreSummary entry;
  final String? parentTitle;
  final bool showDmBadge;

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cover = entry.cover;
    return ListTile(
      key: Key('lore-${entry.id}'),
      leading: cover == null
          ? const CircleAvatar(child: Icon(Icons.menu_book_outlined))
          : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AuthenticatedImage(url: cover, width: 48, height: 48, compact: true),
            ),
      title: Text(entry.title),
      subtitle: parentTitle == null ? null : Text(context.l10n.loreTabIn(parentTitle!)),
      trailing: showDmBadge
          ? DmOnlyBadge(key: Key('lore-dm-badge-${entry.id}'), campaignId: entry.campaignId)
          : null,
      selected: selected,
      onTap: onTap,
    );
  }
}
