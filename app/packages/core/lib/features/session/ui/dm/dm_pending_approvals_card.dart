import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/characters/change_detail.dart';
import '../../../../core/characters/models.dart';
import '../../../../core/motion/rest_celebration.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/systems/game_system_ui.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/theme/textures.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../../core/ui/offline_widgets.dart' show describeDataAge;
import '../../../characters/data/characters_controller.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';
import 'dm_pending_rows.dart';

class DmPendingApprovalsCard extends ConsumerWidget {
  const DmPendingApprovalsCard({super.key, required this.campaignId});

  final String campaignId;

  static const _shown = 3;

  ChangeRequestsKey get _pendingKey =>
      (campaignId: campaignId, status: ChangeRequestStatus.pending);

  Future<void> _approveRest(BuildContext context, WidgetRef ref, RestRequest request) async {
    final done = await runTableAction(
      context,
      () => ref.read(restRequestsControllerProvider(campaignId).notifier).approve(request),
      success: context.l10n.sessionDmRestApproved(request.characterName),
    );
    final option = restOptionOf(
      ref.read(campaignSystemUiProvider(campaignId)).restOptions,
      request.kind,
    );
    if (done && context.mounted && option != null) showRestCelebration(context, option);
  }

  Future<void> _rejectRest(BuildContext context, WidgetRef ref, RestRequest request) =>
      runTableAction(
        context,
        () => ref.read(restRequestsControllerProvider(campaignId).notifier).reject(request),
        success: context.l10n.sessionDmRestRejected(request.characterName),
      );

  Future<void> _reviewRest(BuildContext context, WidgetRef ref, RestRequest request) async {
    final approve = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: Key('rest-review-dialog-${request.id}'),
        title: Text(request.characterName),
        content: Text(ref.read(campaignSystemUiProvider(campaignId)).describeRest(request.pending)),
        actions: [
          TextButton(
            key: Key('rest-reject-${request.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.sessionDmReject),
          ),
          FilledButton(
            key: Key('rest-review-approve-${request.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.sessionDmApprove),
          ),
        ],
      ),
    );
    if (approve == null || !context.mounted) return;
    approve ? await _approveRest(context, ref, request) : await _rejectRest(context, ref, request);
  }

  Future<void> _approveChange(BuildContext context, WidgetRef ref, ChangeRequest request) =>
      runTableAction(context, () async {
        try {
          await ref
              .read(changeRequestsControllerProvider(_pendingKey).notifier)
              .approve(request.id);
        } catch (_) {
          ref.invalidate(changeRequestsControllerProvider);
          rethrow;
        }
      }, success: context.l10n.sessionDmRequestApproved);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final rests = ref.watch(restRequestsControllerProvider(campaignId)).value ?? const [];
    final changes = ref.watch(changeRequestsControllerProvider(_pendingKey)).value ?? const [];
    final total = rests.length + changes.length;
    if (total == 0) return const SizedBox.shrink();
    final system = ref.watch(campaignSystemUiProvider(campaignId));
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final rows = <Widget>[
      for (final request in rests)
        DmPendingRow(
          key: Key('rest-petition-${request.id}'),
          icon: restOptionOf(system.restOptions, request.kind)?.icon ?? AppIcons.moon,
          title: request.characterName,
          summary: [
            system.describeRest(request.pending),
            if (request.requestedAt case final at?) describeDataAge(at.toLocal(), DateTime.now()),
          ].join(' · '),
          reviewKey: Key('rest-review-${request.id}'),
          approveKey: Key('rest-approve-${request.id}'),
          onReview: () => _reviewRest(context, ref, request),
          onApprove: () => _approveRest(context, ref, request),
        ),
      for (final request in changes)
        DmPendingRow(
          key: Key('pending-change-${request.id}'),
          icon: AppIcons.quill,
          title: [
            if (request.characterName.isNotEmpty) request.characterName,
            system.requestTypeLabel(context, request.type),
          ].join(' · '),
          summary: changeSummary(
            system.describeChangeRequest(request) ??
                describeCoreChange(request) ??
                PlainChangeDetail(genericPayloadLines(request.payload)),
            type: request.type,
            typeLabel: system.requestTypeLabel(context, request.type),
            formatMoney: system.formatMoney,
          ),
          reviewKey: Key('pending-review-${request.id}'),
          approveKey: Key('pending-approve-${request.id}'),
          onReview: () => context.push(AppRoutes.changeRequests(campaignId)),
          onApprove: () => _approveChange(context, ref, request),
        ),
    ];

    return ReservedGold(
      reason: GoldReason.pending,
      child: RuneCard(
        key: const Key('dm-pending'),
        borderColor: tokens.oldGold,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.sessionDmPending,
                      key: const Key('dm-pending-title'),
                      style: theme.textTheme.titleMedium?.copyWith(color: tokens.oldGoldText),
                    ),
                  ),
                  Text(
                    '$total',
                    key: const Key('dm-pending-count'),
                    style: theme.textTheme.titleMedium
                        ?.merge(AppTypography.numeric)
                        .copyWith(color: tokens.oldGoldText),
                  ),
                ],
              ),
            ),
            DmPendingRows(rows: rows, shown: _shown),
            if (changes.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('dm-change-requests'),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
                  onPressed: () => context.push(AppRoutes.changeRequests(campaignId)),
                  child: Text(strings.sessionDmChangeRequests(changes.length)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
