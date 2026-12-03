import '../../../core/alerts/session_alerts.dart';
import '../../../l10n/core_localizations.dart';

String alertKindLabel(CoreLocalizations l, AlertKind kind) => switch (kind) {
  AlertKind.levelGranted => l.alertKindLevelGranted,
  AlertKind.secretMessage => l.alertKindSecretMessage,
  AlertKind.requestApproved => l.alertKindRequestApproved,
  AlertKind.requestRejected => l.alertKindRequestRejected,
  AlertKind.rest => l.alertKindRest,
  AlertKind.newDay => l.alertKindNewDay,
  AlertKind.shopOpened => l.alertKindShopOpened,
  AlertKind.yourTurn => l.alertKindYourTurn,
  AlertKind.sessionStarted => l.alertKindSessionStarted,
  AlertKind.removed => l.alertKindRemoved,
  AlertKind.dmRequest => l.alertKindDmRequest,
};

String alertCueLabel(CoreLocalizations l, AlertCue cue) => switch (cue) {
  AlertCue.spend => l.alertCueSpend,
  AlertCue.recover => l.alertCueRecover,
  AlertCue.damage => l.alertCueDamage,
  AlertCue.heal => l.alertCueHeal,
  AlertCue.down => l.alertCueDown,
  AlertCue.concentration => l.alertCueConcentration,
  AlertCue.dice => l.alertCueDice,
  AlertCue.activation => l.alertCueActivation,
  _ => cue.id,
};

final gameCues = [
  for (final cue in AlertCue.values)
    if (cue.group == AlertGroup.game) cue,
];
