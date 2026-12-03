import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../../characters/data/characters_controller.dart';
import '../../session/data/session_controllers.dart';
import '../../session/ui/player/todo_items.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';

class CampaignCard extends ConsumerWidget {
  const CampaignCard({super.key, required this.campaign});

  final CampaignSummary campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDm = campaign.myRole.isAtLeastDm;
    final alerts = isDm
        ? ref.watch(pendingApprovalsCountProvider(campaign.id))
        : ref.watch(campaignTodoUnseenProvider(campaign.id));
    return Card(
      key: Key('campaign-${campaign.id}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.campaign(campaign.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        campaign.name,
                        key: Key('campaign-name-${campaign.id}'),
                        style: AppTypography.name(theme.textTheme.titleMedium).copyWith(
                          fontWeight: FontWeight.w400,
                          fontVariations: const [FontVariation.weight(400)],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isDm ? _dmLine(context, ref) : _playerLine(context, ref),
                        key: Key('campaign-role-${campaign.id}'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.tokens.boneMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (alerts > 0) ...[
                  const SizedBox(width: 8),
                  AlertsBadge(
                    key: Key('campaign-alerts-${campaign.id}'),
                    count: alerts,
                    tooltip: isDm
                        ? context.l10n.campaignCardToApprove(alerts)
                        : context.l10n.campaignCardToDo(alerts),
                  ),
                ],
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dmLine(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(campaignDetailControllerProvider(campaign.id)).value?.members;
    if (members == null) return l10n.campaignCardDm;
    final players = members.where((m) => m.role == CampaignRole.player).length;
    return l10n.campaignCardDmPlayers(players);
  }

  String _playerLine(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final me = auth is AuthSignedIn ? auth.user.id : null;
    final characters = ref.watch(campaignCharactersControllerProvider(campaign.id)).value;
    if (characters == null) return l10n.campaignCardPlayer;
    final mine = characters.where((c) => c.ownerUserId == me).toList();
    if (mine.isEmpty) return l10n.campaignCardPlayerNoCharacter;
    return [
      for (final c in mine)
        if (c.status == CharacterStatus.active) c.name,
      for (final c in mine)
        if (c.status != CharacterStatus.active) c.name,
    ].join(' · ');
  }
}

class AlertsBadge extends StatelessWidget {
  const AlertsBadge({super.key, required this.count, required this.tooltip});

  final int count;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = Theme.of(context).colorScheme;
    return ReservedGold(
      reason: GoldReason.pending,
      child: Tooltip(
        message: tooltip,
        child: Container(
          constraints: const BoxConstraints(minWidth: 28),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: tokens.oldGold,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge
                ?.merge(AppTypography.numeric)
                .copyWith(color: scheme.onSecondary),
          ),
        ),
      ),
    );
  }
}
