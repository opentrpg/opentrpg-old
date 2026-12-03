import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/stale_data.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/style_background.dart';
import '../../../../core/ui/adaptive_scaffold.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../characters/ui/characters_tab.dart';
import '../../../items/ui/homebrew_tab.dart';
import '../../../items/ui/shops_tab.dart';
import '../../../library/ui/library_page.dart';
import '../../../lore/ui/lore_entry_page.dart';
import '../../../lore/ui/lore_tab.dart';
import '../../../maps/ui/map_viewer_page.dart';
import '../../../maps/ui/maps_tab.dart';
import '../../../sessions/ui/journal_tab.dart';
import '../../../sessions/ui/sessions_tab.dart';
import '../../data/campaigns_controller.dart';
import '../../data/campaigns_repository.dart';
import '../../domain/campaign_models.dart';
import '../members_section.dart';
import 'campaign_section_labels.dart';
import 'campaign_settings_section.dart';

export 'campaign_section_labels.dart';

enum CampaignSection {
  characters('characters', AppIcons.hood),
  lore('lore', AppIcons.book),
  maps('maps', AppIcons.map),
  sessions('sessions', AppIcons.calendar),
  journal('journal', AppIcons.quill),
  members('members', AppIcons.users),
  shops('shops', AppIcons.coins),
  library('library', AppIcons.scroll),
  content('content', AppIcons.anvil),
  settings('settings', AppIcons.castle);

  const CampaignSection(this.path, this.icon);

  final String path;
  final AppIcons icon;
}

class CampaignSectionPage extends ConsumerWidget {
  const CampaignSectionPage({super.key, required this.campaignId, required this.section});

  final String campaignId;
  final CampaignSection section;

  static Widget _content(BuildContext context, CampaignSection section, CampaignDetail campaign) =>
      switch (section) {
        CampaignSection.characters => CharactersTab(campaign: campaign),
        CampaignSection.lore => ListDetailLayout(
          list: LoreTab(campaign: campaign),
          placeholder: context.l10n.campaignSectionLorePlaceholder,
          detailBuilder: (context, id) => LoreEntryPage(campaignId: campaign.id, entryId: id),
        ),
        CampaignSection.maps => ListDetailLayout(
          list: MapsTab(campaign: campaign),
          placeholder: context.l10n.campaignSectionMapsPlaceholder,
          detailBuilder: (context, id) => MapViewerPage(campaignId: campaign.id, mapId: id),
        ),
        CampaignSection.sessions => SessionsTab(campaign: campaign),
        CampaignSection.journal => JournalTab(campaign: campaign),
        CampaignSection.members => MembersSection(campaign: campaign),
        CampaignSection.shops => ShopsTab(campaign: campaign),
        CampaignSection.library => const SizedBox.shrink(),
        CampaignSection.content => HomebrewTab(campaign: campaign),
        CampaignSection.settings => CampaignSettingsSection(campaign: campaign),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (section == CampaignSection.library) return LibraryPage(campaignId: campaignId);
    final detail = ref.watch(campaignDetailControllerProvider(campaignId));
    return Scaffold(
      key: Key('section-${section.path}'),
      appBar: AppBar(title: Text(section.labelIn(context.l10n))),
      body: StyleBackground(
        child: OfflineBannerLayout(
          scopes: [staleTree(CampaignsRepository.campaignPath(campaignId))],
          child: detail.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(describeCampaignError(error), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => ref.invalidate(campaignDetailControllerProvider(campaignId)),
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.campaignSectionRetry),
                    ),
                  ],
                ),
              ),
            ),
            data: (campaign) => _content(context, section, campaign),
          ),
        ),
      ),
    );
  }
}
