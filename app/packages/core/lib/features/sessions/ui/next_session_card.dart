import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/styled_card.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../characters/data/characters_controller.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import 'session_widgets.dart';

class NextSessionCard extends ConsumerWidget {
  const NextSessionCard({super.key, this.showAction = true, this.margin});

  final bool showAction;

  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(mySessionsControllerProvider).value;
    if (sessions == null || sessions.isEmpty) return const SizedBox.shrink();
    final campaigns = ref.watch(campaignsControllerProvider).value;
    final s = pickNextSession(
      sessions,
      now: ref.watch(sessionsClockProvider)(),
      campaignIds: campaigns?.map((c) => c.id).toSet(),
    );
    if (s == null) return const SizedBox.shrink();
    final strings = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final role = campaigns?.where((c) => c.id == s.campaignId).firstOrNull?.myRole;
    final confirmed = s.counts.yes;

    return StyledCard(
      key: const Key('next-session-card'),
      margin: margin ?? const EdgeInsets.fromLTRB(16, 12, 16, 0),
      onTap: () => context.push(AppRoutes.session(s.campaignId, s.id)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIcon(AppIcons.calendar, size: 20, color: tokens.boneMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.sessionsNextTitle,
                    style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${s.campaignName} · ${sessionHeading(s.number, s.title, strings)}',
              key: const Key('next-session-title'),
              style: theme.textTheme.titleMedium,
            ),
            Text(
              sessionWhen(s, Localizations.localeOf(context)),
              key: const Key('next-session-when'),
              style: theme.textTheme.bodyLarge?.merge(AppTypography.numeric),
            ),
            const SizedBox(height: 2),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  strings.sessionsConfirmed(confirmed),
                  key: const Key('next-session-confirmed'),
                  style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                ),
                KeyedSubtree(
                  key: const Key('next-session-rsvp'),
                  child: MyRsvpLabel(rsvp: s.myRsvp),
                ),
              ],
            ),
            if (showAction && role != null) ...[
              const SizedBox(height: 12),
              _OpenAction(session: s, role: role),
            ],
          ],
        ),
      ),
    );
  }
}

class _OpenAction extends ConsumerWidget {
  const _OpenAction({required this.session, required this.role});

  final Session session;
  final CampaignRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignId = session.campaignId;
    if (role.isAtLeastDm) {
      return FilledButton(
        key: const Key('next-session-open'),
        onPressed: () => context.push(AppRoutes.campaignDmView(campaignId)),
        child: Text(context.l10n.sessionsOpenTable),
      );
    }
    final auth = ref.watch(authControllerProvider);
    final me = auth is AuthSignedIn ? auth.user.id : null;
    final mine = [
      for (final c in ref.watch(campaignCharactersControllerProvider(campaignId)).value ?? const [])
        if (c.ownerUserId == me) c,
    ];
    final character =
        mine.where((c) => c.status == CharacterStatus.active).firstOrNull ?? mine.firstOrNull;
    return FilledButton(
      key: const Key('next-session-open'),
      onPressed: () => context.push(
        character == null ? AppRoutes.campaign(campaignId) : AppRoutes.character(character.id),
      ),
      child: Text(
        character == null
            ? context.l10n.sessionsOpenCampaign
            : context.l10n.sessionsOpenCharacter(character.name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

Session? pickNextSession(
  List<Session> sessions, {
  required DateTime now,
  Set<String>? campaignIds,
}) {
  for (final s in sessions) {
    if (s.hasEnded(now)) continue;
    if (campaignIds != null && !campaignIds.contains(s.campaignId)) continue;
    return s;
  }
  return null;
}
