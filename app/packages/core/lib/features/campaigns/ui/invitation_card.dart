import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import 'feedback.dart';

class InvitationCard extends ConsumerWidget {
  const InvitationCard({super.key, required this.invitation});

  final MyInvitation invitation;

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.maybeOf(context);
    final l10n = context.l10n;
    final ok = await runAction(
      context,
      () => ref.read(myInvitationsControllerProvider.notifier).accept(invitation),
      success: l10n.campaignInvitationJoined(invitation.campaignName),
      errors: {404: l10n.campaignInvitationGone, 409: l10n.campaignInvitationAlreadyMember},
    );
    if (ok) router?.push(AppRoutes.campaign(invitation.campaignId));
  }

  Future<void> _decline(BuildContext context, WidgetRef ref) => runAction(
    context,
    () => ref.read(myInvitationsControllerProvider.notifier).decline(invitation),
    success: context.l10n.campaignInvitationDeclined,
    errors: {404: context.l10n.campaignInvitationGone},
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return ReservedGold(reason: GoldReason.pending, child: _invitation(context, ref, theme));
  }

  Widget _invitation(BuildContext context, WidgetRef ref, ThemeData theme) {
    final l10n = context.l10n;
    return Card(
      key: Key('invitation-${invitation.id}'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.campaignInvitationTitle(invitation.campaignName),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.campaignInvitationBody(
                invitation.invitedByDisplayName,
                invitation.role.labelIn(l10n, ref.watchGm(context)),
              ),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            OfflineAware(
              builder: (context, canWrite) => Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: Key('invitation-decline-${invitation.id}'),
                    onPressed: !canWrite ? null : () => _decline(context, ref),
                    child: Text(l10n.campaignInvitationDecline),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: Key('invitation-accept-${invitation.id}'),
                    onPressed: !canWrite ? null : () => _accept(context, ref),
                    child: Text(l10n.campaignInvitationAccept),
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
