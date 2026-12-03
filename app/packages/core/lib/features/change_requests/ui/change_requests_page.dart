import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../l10n/core_l10n.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/data/campaigns_repository.dart';
import '../../characters/data/characters_controller.dart';
import 'change_request_card.dart';
import '../../../core/alerts/alert_screens.dart';

export 'change_detail_view.dart';

class ChangeRequestsPage extends ConsumerStatefulWidget {
  const ChangeRequestsPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<ChangeRequestsPage> createState() => _ChangeRequestsPageState();
}

class _ChangeRequestsPageState extends ConsumerState<ChangeRequestsPage> {
  ChangeRequestStatus? _status = ChangeRequestStatus.pending;

  ChangeRequestsKey get _key => (campaignId: widget.campaignId, status: _status);

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final isDm = ref
        .watch(campaignDetailControllerProvider(widget.campaignId))
        .maybeWhen(data: (c) => c.myRole.isAtLeastDm, orElse: () => false);
    final requests = ref.watch(changeRequestsControllerProvider(_key));
    final strings = context.l10n;
    final filters = <(String, ChangeRequestStatus?)>[
      (strings.changeRequestsFilterPending, ChangeRequestStatus.pending),
      (strings.changeRequestsFilterApproved, ChangeRequestStatus.approved),
      (strings.changeRequestsFilterRejected, ChangeRequestStatus.rejected),
      (strings.changeRequestsFilterCancelled, ChangeRequestStatus.cancelled),
      (strings.changeRequestsFilterAll, null),
    ];

    return AlertScreenMarker(
      screen: AlertScreens.approvals(widget.campaignId),
      child: Scaffold(
        appBar: AppBar(
          title: Text(isDm ? strings.changeRequestsTitleToApprove : strings.changeRequestsTitle),
        ),
        body: OfflineBannerLayout(
          scopes: [
            staleTree('${CampaignsRepository.campaignPath(widget.campaignId)}/change-requests'),
          ],
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    for (final (label, status) in filters)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('filter-${status?.apiValue ?? 'all'}'),
                          label: Text(label),
                          selected: _status == status,
                          onSelected: (_) => setState(() => _status = status),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: requests.when(
                  skipLoadingOnReload: true,
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(describeCharacterError(error), textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => ref.invalidate(changeRequestsControllerProvider(_key)),
                            icon: const Icon(Icons.refresh),
                            label: Text(strings.changeRequestsRetry),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (list) => RefreshIndicator(
                    onRefresh: () async => ref.invalidate(changeRequestsControllerProvider(_key)),
                    child: list.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 96),
                              Center(child: Text(strings.changeRequestsEmpty)),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.only(bottom: 24),
                            children: [
                              for (final request in list)
                                ChangeRequestCard(
                                  key: Key('change-request-${request.id}'),
                                  request: request,
                                  listKey: _key,
                                  isDm: isDm,
                                  myUserId: myUserId,
                                ),
                            ],
                          ),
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
