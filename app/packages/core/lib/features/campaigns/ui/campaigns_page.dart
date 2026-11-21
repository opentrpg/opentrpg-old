import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../characters/data/characters_controller.dart';
import '../../session/data/session_controllers.dart';
import '../../sessions/data/sessions_controllers.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import 'campaign_archive_ui.dart';
import 'campaign_form_dialog.dart';
import 'feedback.dart';

/// The pending invitations and "Tus campañas", with a "new campaign" action.
/// Used as the body of the home page; it has its own [Scaffold] to host the
/// floating button.
class CampaignsPage extends ConsumerWidget {
  const CampaignsPage({super.key});

  Future<void> _createCampaign(BuildContext context, WidgetRef ref) async {
    final data = await showDialog<CampaignFormData>(
      context: context,
      builder: (_) => const CampaignFormDialog(title: 'Nueva campaña', submitLabel: 'Crear'),
    );
    if (data == null || !context.mounted) return;
    String? createdId;
    final created = await runAction(
      context,
      () async {
        final campaign = await ref
            .read(campaignsControllerProvider.notifier)
            .create(name: data.name, description: data.description, systemId: data.systemId);
        createdId = campaign.id;
      },
      success: 'Campaña creada.',
      errors: const {400: 'Datos no válidos. Revisa el nombre y la descripción.'},
    );
    // Straight to its content packs and rules, then on to the campaign.
    if (created && createdId != null && context.mounted) {
      await GoRouter.maybeOf(context)?.push(AppRoutes.campaignContentSetup(createdId!));
    }
  }

  Future<void> _reload(WidgetRef ref) {
    // The "Próxima sesión" card of the home page refreshes with the list.
    ref.invalidate(mySessionsControllerProvider);
    return Future.wait([
      ref.read(campaignsControllerProvider.notifier).reload(),
      ref.read(myInvitationsControllerProvider.notifier).reload(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(campaignsControllerProvider);
    // With nothing to list, the empty state carries the actions instead.
    final empty =
        (campaigns.value?.isEmpty ?? false) &&
        (ref.watch(myInvitationsControllerProvider).value?.isEmpty ?? true);

    return Scaffold(
      floatingActionButton: empty
          ? null
          : OfflineAwareFab(
              fabKey: const Key('campaigns-new'),
              onPressed: () => _createCampaign(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Nueva campaña'),
            ),
      body: campaigns.when(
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
                  onPressed: () => ref.invalidate(campaignsControllerProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          final invitations =
              ref.watch(myInvitationsControllerProvider).value ?? const <MyInvitation>[];
          if (items.isEmpty && invitations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => _reload(ref),
              child: ListView(
                children: [
                  EmptyState(
                    key: const Key('campaigns-empty'),
                    icon: AppIcons.castle,
                    title: 'Aún no tienes campañas',
                    message:
                        'Crea una para dirigirla o importa una que ya tengas. '
                        'Si tu DM te invita, la verás aquí.',
                    actions: [
                      OfflineAware(
                        builder: (context, canWrite) => FilledButton.icon(
                          key: const Key('campaigns-new'),
                          onPressed: canWrite ? () => _createCampaign(context, ref) : null,
                          icon: const Icon(Icons.add),
                          label: const Text('Nueva campaña'),
                        ),
                      ),
                      OfflineAware(
                        builder: (context, canWrite) => OutlinedButton.icon(
                          key: const Key('campaigns-empty-import'),
                          onPressed: canWrite ? () => importCampaignArchive(context, ref) : null,
                          icon: const Icon(Icons.file_upload_outlined),
                          label: const Text('Importar campaña'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _reload(ref),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              children: [
                for (final invitation in invitations) _InvitationCard(invitation: invitation),
                if (items.isNotEmpty)
                  const SectionHeader('Tus campañas', padding: EdgeInsets.fromLTRB(0, 12, 0, 4)),
                for (final campaign in items) _CampaignCard(campaign: campaign),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A campaign of "Tus campañas": its name, what the user does in it (their
/// character, or "Diriges · N jugadores") and, in gold, what waits for them
/// there (requests to approve for a DM, unread messages for a player).
class _CampaignCard extends ConsumerWidget {
  const _CampaignCard({required this.campaign});

  final CampaignSummary campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDm = campaign.myRole.isAtLeastDm;
    final alerts = isDm
        ? ref.watch(pendingApprovalsCountProvider(campaign.id))
        : ref.watch(unreadMessagesCountProvider(campaign.id)).value ?? 0;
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
                      // Cinzel at 400: the name heads the card without
                      // outweighing the character and the alerts.
                      Text(
                        campaign.name,
                        key: Key('campaign-name-${campaign.id}'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontVariations: const [FontVariation.weight(400)],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isDm ? _dmLine(ref) : _playerLine(ref),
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
                  _AlertsBadge(
                    key: Key('campaign-alerts-${campaign.id}'),
                    count: alerts,
                    tooltip: isDm
                        ? (alerts == 1 ? '1 por aprobar' : '$alerts por aprobar')
                        : (alerts == 1 ? '1 mensaje sin leer' : '$alerts mensajes sin leer'),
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

  /// "Diriges · N jugadores" (just "Diriges" until the members load).
  String _dmLine(WidgetRef ref) {
    final members = ref.watch(campaignDetailControllerProvider(campaign.id)).value?.members;
    if (members == null) return 'Diriges';
    final players = members.where((m) => m.role == CampaignRole.player).length;
    return 'Diriges · ${players == 1 ? '1 jugador' : '$players jugadores'}';
  }

  /// The name of the user's character ("Jugador" until it loads, or when
  /// they have none yet).
  String _playerLine(WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final me = auth is AuthSignedIn ? auth.user.id : null;
    final characters = ref.watch(campaignCharactersControllerProvider(campaign.id)).value;
    if (characters == null) return 'Jugador';
    final mine = characters.where((c) => c.ownerUserId == me).toList();
    if (mine.isEmpty) return 'Jugador · sin personaje';
    final active = mine.where((c) => c.status == CharacterStatus.active).firstOrNull;
    return (active ?? mine.first).name;
  }
}

/// The count of what waits for the user in a campaign, in gold.
class _AlertsBadge extends StatelessWidget {
  const _AlertsBadge({super.key, required this.count, required this.tooltip});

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

/// A pending invitation: accept it (and open the campaign) or decline it.
class _InvitationCard extends ConsumerWidget {
  const _InvitationCard({required this.invitation});

  final MyInvitation invitation;

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.maybeOf(context);
    final ok = await runAction(
      context,
      () => ref.read(myInvitationsControllerProvider.notifier).accept(invitation),
      success: 'Te has unido a ${invitation.campaignName}.',
      errors: const {404: 'La invitación ya no existe.', 409: 'Ya eres miembro de esta campaña.'},
    );
    if (ok) router?.push(AppRoutes.campaign(invitation.campaignId));
  }

  Future<void> _decline(BuildContext context, WidgetRef ref) => runAction(
    context,
    () => ref.read(myInvitationsControllerProvider.notifier).decline(invitation),
    success: 'Invitación rechazada.',
    errors: const {404: 'La invitación ya no existe.'},
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // An invitation waits for the user's answer.
    return ReservedGold(reason: GoldReason.pending, child: _invitation(context, ref, theme));
  }

  Widget _invitation(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Card(
      key: Key('invitation-${invitation.id}'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Invitación a ${invitation.campaignName}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${invitation.invitedByDisplayName} te invita como ${invitation.role.label}.',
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
                    child: const Text('Rechazar'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: Key('invitation-accept-${invitation.id}'),
                    onPressed: !canWrite ? null : () => _accept(context, ref),
                    child: const Text('Aceptar'),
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
