import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/network/api_error.dart';
import '../../../core/realtime/connection_banner.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/style_background.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaign_sounds.dart';
import '../data/campaigns_controller.dart';
import '../data/campaigns_repository.dart';
import '../domain/campaign_models.dart';
import 'assign_characters_page.dart';
import 'campaign_app_bar.dart';
import 'campaign_mode_scaffold.dart';
import 'campaign_event_alerts.dart';
import 'campaign_request_alerts.dart';
import 'campaign_shell_realtime.dart';

export 'campaign_shell_buttons.dart';
export 'campaign_title.dart';

abstract final class CampaignBranches {
  static const general = 0;
  static const dm = 1;
  static const player = 2;
  static const characters = 3;
}

class CampaignShell extends ConsumerStatefulWidget {
  const CampaignShell({super.key, required this.campaignId, required this.navigationShell});

  final String campaignId;
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<CampaignShell> createState() => _CampaignShellState();
}

class _CampaignShellState extends ConsumerState<CampaignShell>
    with CampaignRequestAlerts, CampaignEventAlerts, CampaignShellRealtime {
  @override
  void initState() {
    super.initState();
    listenRealtime();
  }

  @override
  void didUpdateWidget(CampaignShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.campaignId != widget.campaignId) {
      stopRealtime();
      listenRealtime();
    }
  }

  @override
  void dispose() {
    stopRealtime();
    super.dispose();
  }

  int _roleBranch(CampaignRole? role) => switch (role) {
    null => CampaignBranches.general,
    CampaignRole.player => CampaignBranches.player,
    _ => CampaignBranches.dm,
  };

  void _goHome() => GoRouter.of(context).go(AppRoutes.home);

  void _onBack(CampaignRole? role) {
    final roleBranch = _roleBranch(role);
    if (navigationShell.currentIndex != roleBranch) {
      navigationShell.goBranch(roleBranch);
      return;
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      _goHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(campaignSoundsProvider(campaignId), (_, _) {});
    final detail = ref.watch(campaignDetailControllerProvider(campaignId));
    final campaign = detail.value;
    final role = campaign?.myRole;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack(role);
      },
      child: CampaignModeScaffold(
        campaignId: campaignId,
        role: role,
        navigationShell: navigationShell,
        appBar: buildCampaignAppBar(
          context,
          ref,
          campaignId: campaignId,
          navigationShell: navigationShell,
          campaign: campaign,
          role: role,
          onHome: _goHome,
        ),
        body: StyleBackground(
          child: Column(
            children: [
              ConnectionBanner(campaignId: campaignId),
              UnassignedCharactersBanner(campaignId: campaignId),
              Expanded(
                child: OfflineBannerLayout(
                  scopes: [
                    staleTree(CampaignsRepository.campaignPath(campaignId)),
                    if (ref.watch(campaignSystemUiProvider(campaignId)).staleScope(campaignId)
                        case final scope?)
                      staleTree(scope),
                  ],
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
                              onPressed: () =>
                                  ref.invalidate(campaignDetailControllerProvider(campaignId)),
                              icon: const Icon(Icons.refresh),
                              label: Text(context.l10n.campaignShellRetry),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (_) => navigationShell,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
