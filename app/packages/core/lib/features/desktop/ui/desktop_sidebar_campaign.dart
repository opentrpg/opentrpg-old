import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import 'desktop_place.dart';
import 'desktop_sidebar_group.dart';

export 'desktop_sidebar_group.dart';

typedef DesktopSidebarEntry = Widget Function(
  String key,
  AppIcons icon,
  String label,
  String location,
  DesktopPlace place, {
  Widget? iconWidget,
});

typedef DesktopSidebarSection = ({DesktopSidebarGroup group, List<Widget> entries});

List<DesktopSidebarSection> desktopSidebarSections(
  CoreLocalizations l10n,
  DesktopSidebarEntry item, {
  required String? campaignId,
  required CampaignRole? role,
  required String gm,
  required bool usesMoney,
}) {
  final id = campaignId;
  final inCampaign = id != null && role != null;
  Widget section(String campaignId, CampaignSection section) => item(
    section.path,
    section.icon,
    section.labelIn(l10n),
    AppRoutes.campaignSection(campaignId, section),
    placeOfSection(section),
  );
  final reference = [
    item(
      'compendium',
      AppIcons.book,
      l10n.desktopSidebarCompendium,
      id == null ? AppRoutes.compendium : AppRoutes.campaignCompendium(id),
      DesktopPlace.compendium,
    ),
    item(
      'library',
      AppIcons.scroll,
      l10n.desktopSidebarLibrary,
      id == null ? AppRoutes.library : AppRoutes.campaignDocuments(id),
      DesktopPlace.library,
    ),
    item('dice', AppIcons.dice, l10n.desktopSidebarDice, AppRoutes.dice, DesktopPlace.dice),
  ];
  if (!inCampaign) return [(group: DesktopSidebarGroup.reference, entries: reference)];
  final dm = role.isAtLeastDm;
  final sections = <DesktopSidebarSection>[
    (
      group: DesktopSidebarGroup.game,
      entries: [
        if (dm)
          item(
            'role',
            AppIcons.crown,
            l10n.desktopSidebarDmTable(gm),
            AppRoutes.campaignDmView(id),
            DesktopPlace.role,
          )
        else
          item(
            'role',
            AppIcons.hood,
            l10n.desktopSidebarMySession,
            AppRoutes.campaignPlayerView(id),
            DesktopPlace.role,
          ),
        if (dm)
          item(
            'table',
            AppIcons.screen,
            l10n.desktopSidebarCombatAndMap,
            AppRoutes.campaignTable(id),
            DesktopPlace.table,
          ),
        section(id, CampaignSection.characters),
      ],
    ),
    (
      group: DesktopSidebarGroup.world,
      entries: [
        for (final s in [
          CampaignSection.maps,
          CampaignSection.lore,
          CampaignSection.sessions,
          CampaignSection.journal,
        ])
          section(id, s),
      ],
    ),
    (
      group: DesktopSidebarGroup.trade,
      entries: [
        if (usesMoney) section(id, CampaignSection.shops),
        section(id, CampaignSection.content),
      ],
    ),
    (group: DesktopSidebarGroup.reference, entries: reference),
    (
      group: DesktopSidebarGroup.campaign,
      entries: [section(id, CampaignSection.members), section(id, CampaignSection.settings)],
    ),
  ];
  return [
    for (final s in sections)
      if (s.entries.isNotEmpty) s,
  ];
}
