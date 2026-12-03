import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../desktop/data/desktop_workspace.dart';
import '../../settings/ui/alert_permission_page.dart';

abstract final class AppBranches {
  static const campaigns = 0;
  static const compendium = 1;
  static const dice = 2;
  static const library = 3;
  static const profile = 4;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(desktopUiProvider)) return Scaffold(body: navigationShell);
    final l = context.l10n;
    final invitations = ref.watch(myInvitationsControllerProvider).value?.length ?? 0;
    final onCampaigns = navigationShell.currentIndex == AppBranches.campaigns;
    return AlertPermissionGate(
      route: AppRoutes.alertPermission,
      child: PopScope(
        canPop: onCampaigns,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) navigationShell.goBranch(AppBranches.campaigns);
        },
        child: AdaptiveScaffold(
          body: navigationShell,
          barKey: const Key('app-nav-bar'),
          railKey: const Key('app-nav-rail'),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            AdaptiveDestination(
              key: const Key('nav-campaigns'),
              icon: ReservedGold(
                reason: GoldReason.pending,
                child: Badge(
                  key: const Key('nav-campaigns-badge'),
                  isLabelVisible: invitations > 0,
                  label: Text('$invitations'),
                  child: const AppIcon(AppIcons.castle),
                ),
              ),
              label: l.appShellCampaigns,
            ),
            AdaptiveDestination(
              key: const Key('nav-compendium'),
              icon: const AppIcon(AppIcons.book),
              label: l.appShellCompendium,
            ),
            AdaptiveDestination(
              key: const Key('nav-dice'),
              icon: const AppIcon(AppIcons.dice),
              label: l.appShellDice,
            ),
            AdaptiveDestination(
              key: const Key('nav-library'),
              icon: const AppIcon(AppIcons.scroll),
              label: l.appShellLibrary,
            ),
            AdaptiveDestination(
              key: const Key('nav-profile'),
              icon: const AppIcon(AppIcons.hood),
              label: l.appShellProfile,
            ),
          ],
        ),
      ),
    );
  }
}
