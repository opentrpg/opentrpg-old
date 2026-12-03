import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../l10n/core_l10n.dart';
import '../../session/data/session_controllers.dart';
import '../../session/ui/player/messages_inbox.dart';
import '../domain/campaign_models.dart';

class MessagesButton extends ConsumerWidget {
  const MessagesButton({super.key, required this.campaignId});

  final String campaignId;

  void _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      key: const Key('campaign-messages-sheet'),
      heightFactor: 0.85,
      child: ListView(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 16 + MediaQuery.paddingOf(context).bottom),
        children: [MessagesInbox(campaignId: campaignId)],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadMessagesCountProvider(campaignId)).value ?? 0;
    return IconButton(
      key: const Key('campaign-messages-button'),
      tooltip: context.l10n.campaignShellMessages,
      onPressed: () => _open(context),
      icon: ReservedGold(
        reason: GoldReason.pending,
        child: Badge(
          key: const Key('campaign-messages-badge'),
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const AppIcon(AppIcons.envelope),
        ),
      ),
    );
  }
}

class ChangeRequestsButton extends ConsumerWidget {
  const ChangeRequestsButton({super.key, required this.campaign, this.onPressed});

  final CampaignDetail campaign;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDm = campaign.myRole.isAtLeastDm;
    final pending = isDm ? ref.watch(pendingApprovalsCountProvider(campaign.id)) : 0;
    return IconButton(
      key: const Key('change-requests-button'),
      tooltip: isDm
          ? context.l10n.campaignShellToApprove
          : context.l10n.campaignShellMenuChangeRequests,
      onPressed: onPressed ?? () => context.push(AppRoutes.changeRequests(campaign.id)),
      icon: ReservedGold(
        reason: GoldReason.pending,
        child: Badge(
          key: const Key('change-requests-badge'),
          isLabelVisible: pending > 0,
          label: Text('$pending'),
          child: const AppIcon(AppIcons.quill),
        ),
      ),
    );
  }
}
