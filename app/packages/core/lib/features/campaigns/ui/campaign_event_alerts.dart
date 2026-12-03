import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/realtime/realtime_events.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../items/data/shops_repository.dart';
import '../../sessions/data/models.dart';
import '../../sessions/data/sessions_repository.dart';
import '../data/campaign_background.dart';
import 'campaign_alert.dart';
import 'campaign_request_alerts.dart';
import 'campaign_shell.dart';

mixin CampaignEventAlerts on ConsumerState<CampaignShell>, CampaignRequestAlerts {
  Set<String>? _openShops;

  String get _campaignId => widget.campaignId;

  void _raise(AlertKind kind, String key, String body, {String? screen, bool once = true}) =>
      raiseShellAlert(ref, _campaignId, kind, key, body, screen: screen, once: once);

  void _tell(String text, String id) {
    if (mounted) showAppMessage(context, text, key: Key('realtime-notice-$id'), persist: false);
  }

  void seedEventAlerts() => unawaited(_shops().then((open) => _openShops ??= open));

  Future<Set<String>?> _shops() async {
    try {
      final shops = await ref.read(shopsRepositoryProvider).list(_campaignId);
      return {
        for (final shop in shops)
          if (shop.isOpen) shop.id,
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> announceEvent(CampaignEvent event, {required bool isDm}) async {
    try {
      switch (event) {
        case SessionUpdated(entityId: final String id):
          await _session(id, event.at, isDm);
        case ShopUpdated(entityId: final String id) when !isDm:
          await _shop(id);
        case RestRequestUpdated(entityId: final String id):
          await announceRest(id, event.at, isDm);
        case ChangeRequestUpdated(entityId: final String id) when isDm:
          await announceChangeRequest(id, event.at);
        default:
          return;
      }
    } catch (_) {
      return;
    }
  }

  Future<void> _session(String id, DateTime? at, bool isDm) async {
    final session = await ref.read(sessionsRepositoryProvider).get(id);
    if (!mounted) return;
    final table = ref.read(campaignTableOpenProvider(_campaignId).notifier);
    if (session.status == SessionStatus.done) {
      table.sessionClosed();
      return;
    }
    final started = session.startedAt;
    if (started == null || session.status != SessionStatus.scheduled) return;
    table.sessionStarted();
    if (isDm || at == null || !freshEvent(started, at)) return;
    final text = context.l10n.campaignShellSessionStarted;
    _raise(AlertKind.sessionStarted, 'session:$id', text);
    _tell(text, 'session-started');
  }

  Future<void> _shop(String id) async {
    final open = await _shops();
    if (open == null || !mounted) return;
    final known = _openShops;
    _openShops = open;
    if (known == null || known.contains(id) || !open.contains(id)) return;
    final shop = await ref.read(shopsRepositoryProvider).get(id);
    if (!mounted) return;
    final text = context.l10n.campaignShellShopOpened(shop.name);
    _raise(
      AlertKind.shopOpened,
      'shop:$id',
      text,
      screen: AlertScreens.shops(_campaignId),
      once: false,
    );
    _tell(text, 'shop-opened');
  }
}
