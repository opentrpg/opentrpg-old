import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../data/campaigns_controller.dart';

void raiseCampaignAlert(
  WidgetRef ref, {
  required String campaignId,
  required String fallbackTitle,
  required AlertKind kind,
  required String key,
  required String body,
  AlertCue? cue,
  bool secret = false,
}) {
  final title = ref.read(campaignDetailControllerProvider(campaignId)).value?.name ?? fallbackTitle;
  final alert = SessionAlert(
    kind: kind,
    key: key,
    campaignId: campaignId,
    title: title,
    body: body,
    cue: cue,
    secret: secret,
  );
  unawaited(ref.read(sessionAlertsProvider).deliver(alert));
}
