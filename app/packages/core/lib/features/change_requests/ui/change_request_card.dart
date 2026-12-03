import 'package:dio/dio.dart' show DioException;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../sessions/domain/session_dates.dart';
import '../../characters/data/characters_controller.dart';
import 'change_detail_view.dart';
import 'change_request_comment_dialog.dart';

class ChangeRequestCard extends ConsumerWidget {
  const ChangeRequestCard({
    super.key,
    required this.request,
    required this.listKey,
    required this.isDm,
    required this.myUserId,
  });

  final ChangeRequest request;
  final ChangeRequestsKey listKey;
  final bool isDm;
  final String myUserId;

  ChangeRequestsController _controller(WidgetRef ref) =>
      ref.read(changeRequestsControllerProvider(listKey).notifier);

  Future<void> Function() _guard(WidgetRef ref, Future<void> Function() action) => () async {
    try {
      await action();
    } on DioException catch (error) {
      if (error.response?.statusCode == 409) {
        ref.invalidate(changeRequestsControllerProvider);
      }
      rethrow;
    }
  };

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => ChangeRequestCommentDialog(
        title: context.l10n.changeRequestsApproveTitle,
        label: context.l10n.changeRequestsApproveLabel,
        confirmLabel: context.l10n.changeRequestsApprove,
        required: false,
      ),
    );
    if (comment == null || !context.mounted) return;
    await runAction(
      context,
      _guard(
        ref,
        () => _controller(ref).approve(request.id, comment: comment.isEmpty ? null : comment),
      ),
      success: context.l10n.changeRequestsApproved,
      describe: describeCharacterError,
    );
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => ChangeRequestCommentDialog(
        title: context.l10n.changeRequestsRejectTitle,
        label: context.l10n.changeRequestsRejectLabel,
        confirmLabel: context.l10n.changeRequestsReject,
        required: true,
      ),
    );
    if (comment == null || !context.mounted) return;
    await runAction(
      context,
      _guard(ref, () => _controller(ref).reject(request.id, comment: comment)),
      success: context.l10n.changeRequestsRejected,
      describe: describeCharacterError,
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.changeRequestsCancelTitle,
      message: context.l10n.changeRequestsCancelMessage,
      confirmLabel: context.l10n.changeRequestsCancelTitle,
    );
    if (!confirmed || !context.mounted) return;
    await runAction(
      context,
      _guard(ref, () => _controller(ref).cancel(request.id)),
      success: context.l10n.changeRequestsCancelled,
      describe: describeCharacterError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = context.l10n;
    final r = request;
    final canResolve = r.isPending && isDm;
    final canCancel = r.isPending && r.requestedByUserId == myUserId;
    final system = ref.watch(campaignSystemUiProvider(listKey.campaignId));

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpansionTile(
            key: Key('change-request-tile-${r.id}'),
            title: Text(
              r.characterName.isEmpty ? strings.changeRequestsCharacter : r.characterName,
            ),
            subtitle: Text(
              '${system.requestTypeLabel(context, r.type)} · ${r.status.label}\n'
              '${strings.changeRequestsRequestedBy(r.requestedByDisplayName)}'
              '${r.createdAt == null ? '' : ' · ${formatNumericDateTime(r.createdAt!.toLocal(), Localizations.localeOf(context))}'}',
            ),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              ChangeDetailView(request: r),
              if (r.resolvedByDisplayName != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${strings.changeRequestsResolvedBy(r.resolvedByDisplayName!)}'
                  '${r.resolvedAt == null ? '' : ' · ${formatNumericDateTime(r.resolvedAt!.toLocal(), Localizations.localeOf(context))}'}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (r.comment != null) ...[
                const SizedBox(height: 4),
                Text(strings.changeRequestsComment(r.comment!), style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
          if (canResolve || canCancel)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (canResolve) ...[
                    FilledButton(
                      key: Key('approve-${r.id}'),
                      onPressed: () => _approve(context, ref),
                      child: Text(strings.changeRequestsApprove),
                    ),
                    OutlinedButton(
                      key: Key('reject-${r.id}'),
                      onPressed: () => _reject(context, ref),
                      child: Text(strings.changeRequestsReject),
                    ),
                  ],
                  if (canCancel)
                    OutlinedButton(
                      key: Key('cancel-${r.id}'),
                      onPressed: () => _cancel(context, ref),
                      child: Text(strings.changeRequestsCancelTitle),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
