import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../../core/realtime/realtime_events.dart';
import '../../../core/realtime/realtime_provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../characters/data/characters_controller.dart';
import '../../characters/data/characters_repository.dart';
import '../data/campaign_background.dart';
import '../data/campaigns_controller.dart';
import 'campaign_alert.dart';
import 'campaign_shell.dart';

mixin CampaignShellRealtime on ConsumerState<CampaignShell> {
  final List<ProviderSubscription<Object?>> _listened = [];
  StreamSubscription<CampaignEvent>? _notices;

  String get campaignId => widget.campaignId;
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  void listenRealtime() {
    _listened
      ..add(ref.listenManual(campaignRealtimeProvider(campaignId), (_, _) {}))
      ..add(ref.listenManual(campaignBackgroundProvider(campaignId), (_, _) {}));
    _notices = ref.read(realtimeHubProvider).events.listen(_onRealtimeEvent);
  }

  void stopRealtime() {
    for (final subscription in _listened) {
      subscription.close();
    }
    _listened.clear();
    unawaited(_notices?.cancel());
    _notices = null;
  }

  void _alert(AlertKind kind, String key, String body, {AlertCue? cue, bool secret = false}) =>
      raiseCampaignAlert(
        ref,
        campaignId: campaignId,
        fallbackTitle: context.l10n.campaignShellDefaultName,
        kind: kind,
        key: key,
        body: body,
        cue: cue,
        secret: secret,
      );

  void _onMembershipRemoved() {
    ref.invalidate(campaignsControllerProvider);
    _alert(AlertKind.removed, 'removed:$campaignId', context.l10n.campaignShellRemoved);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final router = GoRouter.of(context);
    router.go(AppRoutes.home);
    if (messenger != null) {
      showAppMessageWith(
        messenger,
        context.l10n.campaignShellRemoved,
        key: const Key('realtime-notice-removed'),
      );
    }
  }

  Future<CharacterDetail?> _ownCharacter(String characterId) async {
    final auth = ref.read(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : null;
    if (myUserId == null) return null;
    final known = ref.read(campaignCharactersControllerProvider(campaignId)).value;
    if (known != null &&
        !known.any(
          (c) => c.id.toLowerCase() == characterId.toLowerCase() && c.ownerUserId == myUserId,
        )) {
      return null;
    }
    try {
      final character = await ref.read(characterControllerProvider(characterId).future);
      return character.ownerUserId == myUserId ? character : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _announceSystemEvent(UnknownCampaignEvent event) async {
    final notice = await ref
        .read(campaignSystemUiProvider(campaignId))
        .playerNotice(event, ownCharacter: _ownCharacter);
    if (notice == null || !mounted) return;
    if (notice.alert case final kind?) {
      final target = event.characterId ?? event.entityId ?? '';
      _alert(kind, '${notice.id}:$target', notice.text, cue: notice.cue);
    }
    final key = 'realtime-notice-${notice.id}';
    final icon = notice.icon;
    final tokens = context.tokens;
    showAppMessage(
      context,
      notice.text,
      key: Key(key),
      icon: icon == null
          ? null
          : AppIcon(icon, key: Key('$key-icon'), size: 20, color: tokens.ember),
      action: notice.openSession
          ? SnackBarAction(
              label: context.l10n.campaignShellView,
              onPressed: () => navigationShell.goBranch(CampaignBranches.player),
            )
          : null,
    );
  }

  Future<void> _announceResolvedRequest(String? requestId) async {
    if (requestId == null) return;
    try {
      final request = await ref.read(charactersRepositoryProvider).changeRequest(requestId);
      if (!mounted) return;
      final accepted = switch (request.status) {
        ChangeRequestStatus.approved => true,
        ChangeRequestStatus.rejected => false,
        _ => null,
      };
      if (accepted == null) return;
      final l10n = context.l10n;
      final name = request.characterName;
      final type = request.typeLabel.toLowerCase();
      final suffix = request.comment == null ? '' : ': ${request.comment}';
      final gm = ref.readGm(context, campaignId);
      final text = switch ((request.type == ChangeRequestType.activate, accepted)) {
        (true, true) => l10n.campaignShellActivateAccepted(name, suffix, gm),
        (true, false) => l10n.campaignShellActivateRejected(name, suffix, gm),
        (false, true) => l10n.campaignShellRequestAccepted(type, name, suffix, gm),
        (false, false) => l10n.campaignShellRequestRejected(type, name, suffix, gm),
      };
      _alert(
        AlertKind.requestResolved,
        'request:$requestId',
        text,
        cue: accepted ? AlertCue.approved : AlertCue.rejected,
      );
      showAppMessage(
        context,
        text,
        action: SnackBarAction(
          label: l10n.campaignShellView,
          onPressed: () => context.push(AppRoutes.character(request.characterId)),
        ),
        key: const Key('realtime-notice-request-resolved'),
      );
    } catch (_) {
      return;
    }
  }

  void _onRealtimeEvent(CampaignEvent received) {
    if (!mounted || !received.isFor(campaignId)) return;
    final event = received;
    if (event is MembershipRemoved) {
      _onMembershipRemoved();
      return;
    }
    if (event is ChangeRequestResolved) {
      unawaited(_announceResolvedRequest(event.entityId));
      return;
    }
    final role = ref.read(campaignDetailControllerProvider(campaignId)).value?.myRole;
    if (role == null || role.isAtLeastDm) return;
    if (event is UnknownCampaignEvent) {
      unawaited(_announceSystemEvent(event));
      return;
    }
    if (event is! MessageReceived) return;
    final id = event.entityId ?? '${event.at}';
    _alert(AlertKind.secretMessage, 'message:$id', '', cue: AlertCue.message, secret: true);
    const key = 'realtime-notice-message';
    final tokens = context.tokens;
    showAppMessage(
      context,
      context.l10n.campaignShellDmMessage(ref.readGm(context, campaignId)),
      key: const Key(key),
      icon: AppIcon(AppIcons.seal, key: const Key('$key-icon'), size: 20, color: tokens.blood),
      action: SnackBarAction(
        label: context.l10n.campaignShellView,
        onPressed: () => navigationShell.goBranch(CampaignBranches.player),
      ),
    );
  }
}
