import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/desktop_workspace.dart';
import 'desktop_campaign_picker.dart';
import 'desktop_location.dart';
import 'desktop_sidebar_campaign.dart';
import 'desktop_sidebar_item.dart';

class DesktopSidebar extends ConsumerWidget {
  const DesktopSidebar({
    super.key,
    required this.state,
    required this.workspace,
    required this.host,
  });

  final DesktopWorkspaceState state;
  final DesktopWorkspace workspace;
  final DesktopTabsHost host;

  static const width = 248.0;
  static const foldedWidth = 64.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final folded = state.collapsed;
    final here = describeLocation(state.current.location, (id) => ref.watchGm(context, id), l10n);
    final campaignId = state.campaignId;
    final campaign = campaignId == null
        ? null
        : ref.watch(campaignDetailControllerProvider(campaignId)).value;
    final invitations = ref.watch(myInvitationsControllerProvider).value?.length ?? 0;
    final user = switch (ref.watch(authControllerProvider)) {
      AuthSignedIn(:final user) => user,
      _ => null,
    };

    Widget item(
      String key,
      AppIcons icon,
      String label,
      String location,
      DesktopPlace place, {
      Widget? iconWidget,
    }) => DesktopSidebarItem(
      itemKey: Key('desktop-nav-$key'),
      icon: iconWidget ?? AppIcon(icon, size: 20),
      label: label,
      folded: folded,
      selected:
          here.place == place &&
          (place.index > DesktopPlace.profile.index ? here.campaignId == campaignId : true),
      onOpen: (newTab) => host.open(location, newTab: newTab),
    );

    final role = campaign?.myRole;
    return AnimatedContainer(
      key: const Key('desktop-sidebar'),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: folded ? foldedWidth : width,
      decoration: BoxDecoration(
        color: tokens.stone,
        border: Border(right: BorderSide(color: tokens.rune)),
      ),
      clipBehavior: Clip.hardEdge,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: (folded ? foldedWidth : width) - 1,
        maxWidth: (folded ? foldedWidth : width) - 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                children: [
                  item(
                    'campaigns',
                    AppIcons.castle,
                    l10n.desktopSidebarCampaigns,
                    AppRoutes.home,
                    DesktopPlace.campaigns,
                    iconWidget: ReservedGold(
                      reason: GoldReason.pending,
                      child: Badge(
                        isLabelVisible: invitations > 0,
                        label: Text('$invitations'),
                        child: const AppIcon(AppIcons.castle, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DesktopCampaignPicker(
                    campaign: campaign,
                    folded: folded,
                    onPick: workspace.pickCampaign,
                    onAll: () => host.open(AppRoutes.home),
                  ),
                  if (campaignId != null && role != null) ...[
                    const SizedBox(height: 4),
                    ...desktopCampaignEntries(
                      l10n,
                      campaignId,
                      role,
                      item,
                      gm: ref.watchGm(context, campaignId),
                      usesMoney: ref.watch(campaignSystemUiProvider(campaignId)).usesMoney,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    child: Divider(height: 1, color: tokens.rune),
                  ),
                  item(
                    'compendium',
                    AppIcons.book,
                    l10n.desktopSidebarCompendium,
                    campaignId == null
                        ? AppRoutes.compendium
                        : AppRoutes.campaignCompendium(campaignId),
                    DesktopPlace.compendium,
                  ),
                  item(
                    'dice',
                    AppIcons.dice,
                    l10n.desktopSidebarDice,
                    AppRoutes.dice,
                    DesktopPlace.dice,
                  ),
                  item(
                    'library',
                    AppIcons.scroll,
                    l10n.desktopSidebarLibrary,
                    AppRoutes.library,
                    DesktopPlace.library,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: tokens.rune),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  item(
                    'profile',
                    AppIcons.hood,
                    user?.displayName ?? l10n.desktopSidebarProfile,
                    AppRoutes.profile,
                    DesktopPlace.profile,
                  ),
                  DesktopSidebarItem(
                    itemKey: const Key('desktop-nav-fold'),
                    icon: Icon(folded ? Icons.chevron_right : Icons.chevron_left, size: 20),
                    label: l10n.desktopSidebarFold,
                    tooltip: folded
                        ? l10n.desktopSidebarUnfoldTooltip
                        : l10n.desktopSidebarFoldTooltip,
                    folded: folded,
                    selected: false,
                    onOpen: (_) => workspace.toggleSidebar(),
                    menu: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
