import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import 'desktop_place.dart';

typedef DesktopSidebarEntry = Widget Function(
  String key,
  AppIcons icon,
  String label,
  String location,
  DesktopPlace place, {
  Widget? iconWidget,
});

List<Widget> desktopCampaignEntries(
  CoreLocalizations l10n,
  String campaignId,
  CampaignRole role,
  DesktopSidebarEntry item, {
  required String gm,
  required bool usesMoney,
}) => [
  if (role.isAtLeastDm)
    item(
      'role',
      AppIcons.crown,
      l10n.desktopSidebarDmTable(gm),
      AppRoutes.campaignDmView(campaignId),
      DesktopPlace.role,
    )
  else
    item(
      'role',
      AppIcons.hood,
      l10n.desktopSidebarMySession,
      AppRoutes.campaignPlayerView(campaignId),
      DesktopPlace.role,
    ),
  if (role.isAtLeastDm)
    item(
      'table',
      AppIcons.screen,
      l10n.desktopSidebarTable,
      AppRoutes.campaignTable(campaignId),
      DesktopPlace.table,
    ),
  for (final section in CampaignSection.values)
    if (section != CampaignSection.shops || usesMoney)
      item(
        section.path,
        section.icon,
        section == CampaignSection.library ? l10n.desktopSidebarDocuments : section.labelIn(l10n),
        AppRoutes.campaignSection(campaignId, section),
        placeOfSection(section),
      ),
];
