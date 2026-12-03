import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../l10n/core_l10n.dart';
import '../../desktop/data/desktop_workspace.dart';
import '../../session/data/session_controllers.dart';
import '../domain/campaign_models.dart';
import 'campaign_shell.dart';

class CampaignModeScaffold extends ConsumerWidget {
  const CampaignModeScaffold({
    super.key,
    required this.campaignId,
    required this.role,
    required this.navigationShell,
    required this.appBar,
    required this.body,
  });

  final String campaignId;
  final CampaignRole? role;
  final StatefulNavigationShell navigationShell;
  final PreferredSizeWidget appBar;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = this.role;
    if (role == null || ref.watch(desktopUiProvider)) {
      return AdaptiveScaffold(appBar: appBar, body: body);
    }
    final isDm = role.isAtLeastDm;
    final modeBranch = isDm ? CampaignBranches.dm : CampaignBranches.player;
    final unread = isDm ? 0 : (ref.watch(unreadMessagesCountProvider(campaignId)).value ?? 0);
    final current = navigationShell.currentIndex;
    final branches = [modeBranch, CampaignBranches.characters, CampaignBranches.general];
    final selected = branches.indexOf(current);

    return AdaptiveScaffold(
      appBar: appBar,
      body: body,
      barKey: const Key('campaign-mode-bar'),
      railKey: const Key('campaign-mode-rail'),
      selectedIndex: selected < 0 ? 0 : selected,
      onDestinationSelected: (index) {
        final branch = branches[index];
        navigationShell.goBranch(branch, initialLocation: branch == current);
      },
      destinations: [
        if (isDm)
          AdaptiveDestination(
            key: const Key('nav-dm'),
            icon: const AppIcon(AppIcons.crown),
            label: l10n.campaignShellNavDm(ref.watchGm(context, campaignId)),
          )
        else
          AdaptiveDestination(
            key: const Key('nav-player'),
            icon: ReservedGold(
              reason: GoldReason.pending,
              child: Badge(
                key: const Key('nav-player-badge'),
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const AppIcon(AppIcons.hood),
              ),
            ),
            label: l10n.campaignShellNavPlayer,
          ),
        AdaptiveDestination(
          key: const Key('nav-characters'),
          icon: const AppIcon(AppIcons.users),
          label: l10n.campaignShellNavCharacters,
        ),
        AdaptiveDestination(
          key: const Key('nav-general'),
          icon: const AppIcon(AppIcons.compass),
          label: l10n.campaignShellNavGeneral,
        ),
      ],
    );
  }
}
