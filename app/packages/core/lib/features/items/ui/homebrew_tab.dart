import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../content_packs/ui/campaign_content_packs_section.dart';
import '../data/campaign_items_repository.dart';
import '../data/items_controllers.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart' show ItemSummary;
import 'homebrew_form_page.dart';

export 'homebrew_form_page.dart';
import 'item_feedback.dart';
import 'item_search_list.dart';

class HomebrewTab extends ConsumerWidget {
  const HomebrewTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  Future<void> _delete(BuildContext context, WidgetRef ref, ItemSummary item) async {
    final l = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l.homebrewDeleteTitle,
      message: l.homebrewDeleteMessage(item.name),
      confirmLabel: l.itemsDelete,
    );
    if (!confirmed || !context.mounted) return;
    await runItemAction(
      context,
      () => ref.read(homebrewActionsProvider).delete(campaign.id, item.id),
      success: l.homebrewDeleted,
      errors: {409: l.homebrewInUse},
    );
  }

  Future<void> _openForm(BuildContext context, {ItemSummary? editing}) => Navigator.of(context)
      .push<bool>(
        MaterialPageRoute(
          builder: (_) => HomebrewFormPage(campaignId: campaign.id, editing: editing),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDm = campaign.myRole.isAtLeastDm;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isDm
          ? OfflineAwareFab(
              fabKey: const Key('homebrew-new'),
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.homebrewNew),
            )
          : null,
      body: Column(
        children: [
          if (!isDm)
            ExpansionTile(
              key: const Key('content-packs-expander'),
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(context.l10n.homebrewPacks),
              childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              children: [CampaignContentPacksSection(campaignId: campaign.id, editable: false)],
            ),
          Expanded(child: _items(context, ref, isDm)),
        ],
      ),
    );
  }

  Widget _items(BuildContext context, WidgetRef ref, bool isDm) => ItemSearchList(
    campaignId: campaign.id,
    initialSource: ItemSource.all,
    showSourceFilter: true,
    onSelected: (item) =>
        ref.read(campaignSystemUiProvider(campaign.id)).openCatalogItem(context, item.id),
    trailingBuilder: isDm
        ? (context, item) => !item.isHomebrew
              ? null
              : PopupMenuButton<String>(
                  key: Key('homebrew-menu-${item.id}'),
                  onSelected: (value) => value == 'edit'
                      ? _openForm(context, editing: item)
                      : _delete(context, ref, item),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(context.l10n.itemsEdit)),
                    PopupMenuItem(value: 'delete', child: Text(context.l10n.itemsDelete)),
                  ],
                )
        : null,
  );
}
