import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/realtime/realtime_status_icon.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../../desktop/data/desktop_workspace.dart';
import '../domain/campaign_models.dart';
import 'campaign_menu.dart';
import 'campaign_shell.dart';
import 'general/campaign_section_page.dart';

const _titleSpacing = 4.0;

void _onMenu(BuildContext context, String campaignId, CampaignMenuAction action) =>
    switch (action) {
      CampaignMenuAction.changeRequests => context.push(AppRoutes.changeRequests(campaignId)),
      CampaignMenuAction.transactions => context.push(AppRoutes.transactions(campaignId)),
      CampaignMenuAction.settings => context.push(
        AppRoutes.campaignSection(campaignId, CampaignSection.settings),
      ),
      CampaignMenuAction.documents => context.push(AppRoutes.campaignDocuments(campaignId)),
    };

PreferredSizeWidget buildCampaignAppBar(
  BuildContext context,
  WidgetRef ref, {
  required String campaignId,
  required StatefulNavigationShell navigationShell,
  required CampaignDetail? campaign,
  required CampaignRole? role,
  required VoidCallback onHome,
}) {
  final l10n = context.l10n;
  final name = campaign?.name ?? l10n.campaignShellDefaultName;
  final subtitle = role == null
      ? null
      : campaignRoleTitle(role, ref.watchGm(context, campaignId), l10n);
  final theme = Theme.of(context);
  final tokens = context.tokens;
  final nameStyle = AppTypography.name(
    theme.textTheme.titleMedium!.copyWith(color: tokens.bone, height: 1.2),
  );
  final subtitleStyle = theme.textTheme.labelMedium!.copyWith(color: tokens.boneMuted);
  final height = CampaignTitle.heightFor(
    context,
    name: name,
    subtitle: subtitle,
    nameStyle: nameStyle,
    subtitleStyle: subtitleStyle,
    maxWidth:
        MediaQuery.sizeOf(context).width -
        kToolbarHeight -
        2 * kMinInteractiveDimension -
        2 * _titleSpacing,
  );
  return AppBar(
    automaticallyImplyLeading: false,
    toolbarHeight: height,
    titleSpacing: _titleSpacing,
    leading: ref.watch(desktopUiProvider)
        ? null
        : IconButton(
            key: const Key('campaign-home'),
            tooltip: l10n.campaignShellHomeTooltip,
            onPressed: onHome,
            icon: const BackButtonIcon(),
          ),
    title: CampaignTitle(
      name: name,
      subtitle: subtitle,
      nameStyle: nameStyle,
      subtitleStyle: subtitleStyle,
      status: RealtimeStatusIcon.inline(campaignId: campaignId),
    ),
    actions: [
      if (campaign == null)
        const SizedBox(width: kMinInteractiveDimension)
      else if (campaign.myRole.isAtLeastDm)
        ChangeRequestsButton(
          campaign: campaign,
          onPressed: () => navigationShell.goBranch(CampaignBranches.dm),
        )
      else
        MessagesButton(campaignId: campaignId),
      PopupMenuButton<CampaignMenuAction>(
        key: const Key('campaign-menu'),
        tooltip: l10n.campaignShellMoreOptions,
        onSelected: (action) => _onMenu(context, campaignId, action),
        itemBuilder: (_) => campaignMenuItems(l10n, role),
      ),
    ],
  );
}
