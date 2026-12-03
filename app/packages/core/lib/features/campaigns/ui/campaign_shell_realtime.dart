import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/alerts/session_alerts.dart';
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
import '../data/campaign_background.dart';
import '../data/campaigns_controller.dart';
import 'campaign_alert.dart';
import 'campaign_event_alerts.dart';
import 'campaign_request_alerts.dart';
import 'campaign_shell.dart';

mixin CampaignShellRealtime
    on ConsumerState<CampaignShell>, CampaignRequestAlerts, CampaignEventAlerts {
  final List<ProviderSubscription<Object?>> _listened = [];
  StreamSubscription<CampaignEvent>? _notices;

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  void listenRealtime() {
    _listened
      ..add(ref.listenManual(campaignRealtimeProvider(campaignId), (_, _) {}))
      ..add(ref.listenManual(campaignBackgroundProvider(campaignId), (_, _) {}));
    _notices = ref.read(realtimeHubProvider).events.listen(_onRealtimeEvent);
    seedEventAlerts();
  }

  void stopRealtime() {
    for (final subscription in _listened) {
      subscription.close();
    }
    _listened.clear();
    unawaited(_notices?.cancel());
    _notices = null;
  }

  void _alert(
    AlertKind kind,
    String key,
    String body, {
    bool secret = false,
    bool once = false,
    String? screen,
  }) =>
      raiseShellAlert(ref, campaignId, kind, key, body, secret: secret, once: once, screen: screen);

  void _onMembershipRemoved() {
    ref.invalidate(campaignsControllerProvider);
    final name =
        ref.read(campaignDetailControllerProvider(campaignId)).value?.name ??
        context.l10n.campaignShellDefaultName;
    final text = context.l10n.campaignShellRemoved(name);
    _alert(AlertKind.removed, 'removed:$campaignId', text, once: true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final router = GoRouter.of(context);
    router.go(AppRoutes.home);
    if (messenger != null) {
      showAppMessageWith(messenger, text, key: const Key('realtime-notice-removed'));
    }
  }

  Future<CharacterDetail?> _ownCharacter(String characterId) =>
      ownCampaignCharacter(ref, campaignId, characterId);

  Future<void> _announceSystemEvent(UnknownCampaignEvent event) async {
    final notice = await ref
        .read(campaignSystemUiProvider(campaignId))
        .playerNotice(event, ownCharacter: _ownCharacter, read: ref.read);
    if (notice == null || !mounted) return;
    if (notice.alert case final kind?) {
      final target = event.characterId ?? event.entityId ?? '';
      _alert(
        kind,
        notice.key ?? '${notice.id}:$target',
        notice.text,
        once: notice.key != null,
        screen: kind == AlertKind.yourTurn ? AlertScreens.combat(campaignId) : null,
      );
    }
    if (!notice.inApp) return;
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
      persist: false,
      action: notice.openSession
          ? SnackBarAction(
              label: context.l10n.campaignShellView,
              onPressed: () => navigationShell.goBranch(CampaignBranches.player),
            )
          : null,
    );
  }

  void _onRealtimeEvent(CampaignEvent received) {
    if (!mounted || !received.isFor(campaignId)) return;
    final event = received;
    if (event is MembershipRemoved) {
      _onMembershipRemoved();
      return;
    }
    if (event is ChangeRequestResolved) {
      unawaited(announceResolvedRequest(event.entityId));
      return;
    }
    final role = ref.read(campaignDetailControllerProvider(campaignId)).value?.myRole;
    if (role == null) return;
    unawaited(announceEvent(event, isDm: role.isAtLeastDm));
    if (role.isAtLeastDm) return;
    if (event is UnknownCampaignEvent) {
      unawaited(_announceSystemEvent(event));
      return;
    }
    if (event is! MessageReceived) return;
    final id = event.entityId ?? '${event.at}';
    _alert(
      AlertKind.secretMessage,
      'message:$id',
      '',
      secret: true,
      once: true,
      screen: AlertScreens.messages(campaignId),
    );
    const key = 'realtime-notice-message';
    final tokens = context.tokens;
    showAppMessage(
      context,
      context.l10n.campaignShellDmMessage(ref.readGm(context, campaignId)),
      key: const Key(key),
      icon: AppIcon(AppIcons.seal, key: const Key('$key-icon'), size: 20, color: tokens.arcaneText),
      stripe: tokens.arcane,
      persist: false,
      action: SnackBarAction(
        label: context.l10n.campaignShellView,
        onPressed: () => navigationShell.goBranch(CampaignBranches.player),
      ),
    );
  }
}
