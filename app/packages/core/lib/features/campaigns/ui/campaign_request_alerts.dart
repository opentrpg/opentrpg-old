import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/characters/models.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../characters/data/characters_repository.dart';
import '../../session/data/rest_requests_repository.dart';
import 'campaign_alert.dart';
import 'campaign_shell.dart';

mixin CampaignRequestAlerts on ConsumerState<CampaignShell> {
  String get campaignId => widget.campaignId;

  Future<void> announceResolvedRequest(String? requestId) async {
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
      raiseShellAlert(
        ref,
        campaignId,
        accepted ? AlertKind.requestApproved : AlertKind.requestRejected,
        'request:$requestId',
        text,
        once: true,
      );
      showAppMessage(
        context,
        text,
        persist: false,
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

  Future<void> announceRest(String id, DateTime? at, bool isDm) async {
    final request = await ref.read(restRequestsRepositoryProvider).get(id);
    if (!mounted) return;
    if (isDm) {
      if (request.isPending && freshEvent(request.requestedAt, at)) {
        _dmRequest('rest:$id', request.characterName);
      }
      return;
    }
    final approved = switch (request.status) {
      'Approved' => true,
      'Rejected' => false,
      _ => null,
    };
    if (approved == null) return;
    final l10n = context.l10n;
    final gm = ref.readGm(context, campaignId);
    final text = approved
        ? l10n.campaignShellRestApproved(request.characterName, gm)
        : l10n.campaignShellRestRejected(request.characterName, gm);
    raiseShellAlert(
      ref,
      campaignId,
      approved ? AlertKind.requestApproved : AlertKind.requestRejected,
      'rest:$id:${request.status}',
      text,
      once: true,
    );
    showAppMessage(context, text, key: const Key('realtime-notice-rest-resolved'), persist: false);
  }

  Future<void> announceChangeRequest(String id, DateTime? at) async {
    final request = await ref.read(charactersRepositoryProvider).changeRequest(id);
    if (!mounted || request.status != ChangeRequestStatus.pending) return;
    if (freshEvent(request.createdAt, at)) _dmRequest('change:$id', request.characterName);
  }

  void _dmRequest(String key, String character) => raiseShellAlert(
    ref,
    campaignId,
    AlertKind.dmRequest,
    key,
    context.l10n.campaignShellNewRequest(character),
    screen: AlertScreens.approvals(campaignId),
    once: true,
  );
}
