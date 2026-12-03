import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/components.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import 'add_member_dialog.dart';
import 'feedback.dart';
import 'member_role_dialog.dart';
import 'member_tile.dart';

CampaignDetailController _controllerOf(WidgetRef ref, String id) =>
    ref.read(campaignDetailControllerProvider(id).notifier);

class MembersSection extends ConsumerWidget {
  const MembersSection({super.key, required this.campaign});

  final CampaignDetail campaign;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final data = await showDialog<NewMemberData>(
      context: context,
      builder: (_) => AddMemberDialog(
        canAddDm: campaign.myRole.isOwner,
        gm: ref.readGm(context, campaign.id),
        excludedUserIds: {for (final m in campaign.members) m.userId},
      ),
    );
    if (data == null || !context.mounted) return;
    await runAction(
      context,
      () => _controllerOf(ref, campaign.id).invite(data.user.id, data.role),
      success: l10n.membersInvitationSent(
        data.user.displayName,
        data.role.labelIn(l10n, ref.readGm(context, campaign.id)),
      ),
      errors: {409: l10n.membersAlreadyMember},
    );
  }

  Future<void> _cancelInvitation(
    BuildContext context,
    WidgetRef ref,
    CampaignInvitation invitation,
  ) => runAction(
    context,
    () => _controllerOf(ref, campaign.id).cancelInvitation(invitation.id),
    success: context.l10n.membersInvitationCancelled(invitation.displayName),
  );

  Future<void> _changeRole(BuildContext context, WidgetRef ref, Member member) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final role = await showDialog<CampaignRole>(
      context: context,
      builder: (_) => MemberRoleDialog(
        member: member,
        gm: ref.readGm(context, campaign.id),
        onSubmit: (role) => _controllerOf(ref, campaign.id).changeRole(member.userId, role),
      ),
    );
    if (role == null) return;
    showAppMessageWith(messenger, l10n.membersRoleUpdated);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Member member) => runAction(
    context,
    () => _controllerOf(ref, campaign.id).removeMember(member.userId),
    success: context.l10n.membersRemoved(member.displayName),
    errors: {400: context.l10n.membersCannotRemoveOwner},
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final myRole = campaign.myRole;
    final gm = ref.watchGm(context, campaign.id);
    final invitations = myRole.isAtLeastDm
        ? ref.watch(campaignInvitationsProvider(campaign.id)).value ?? const <CampaignInvitation>[]
        : const <CampaignInvitation>[];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (myRole.isAtLeastDm)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OfflineAware(
                builder: (context, canWrite) => FilledButton.tonalIcon(
                  key: const Key('members-add'),
                  style: tonalButtonStyle(context),
                  onPressed: !canWrite ? null : () => _add(context, ref),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: Text(l10n.membersInvite),
                ),
              ),
            ),
          ),
        if (invitations.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.membersPendingInvitations,
              key: const Key('invitations-title'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final invitation in invitations)
            ListTile(
              key: Key('invitation-${invitation.id}'),
              leading: const Icon(Icons.mail_outline),
              title: Text(
                invitation.displayName.isEmpty ? invitation.email : invitation.displayName,
              ),
              subtitle: Text(
                l10n.membersInvitedBy(
                  invitation.role.labelIn(l10n, gm),
                  invitation.invitedByDisplayName,
                ),
              ),
              trailing: OfflineAware(
                builder: (context, canWrite) => IconButton(
                  key: Key('invitation-cancel-${invitation.id}'),
                  tooltip: l10n.membersCancelInvitation,
                  icon: const Icon(Icons.close),
                  onPressed: !canWrite ? null : () => _cancelInvitation(context, ref, invitation),
                ),
              ),
            ),
          const Divider(),
        ],
        for (final member in campaign.members)
          MemberTile(
            member: member,
            isSelf: member.userId == myUserId,
            gm: gm,
            canChangeRole: MemberPermissions.canChangeRole(myRole, member),
            canRemove: MemberPermissions.canRemove(myRole, myUserId, member),
            onAction: (action) => switch (action) {
              MemberAction.changeRole => _changeRole(context, ref, member),
              MemberAction.remove => _remove(context, ref, member),
            },
          ),
      ],
    );
  }
}
