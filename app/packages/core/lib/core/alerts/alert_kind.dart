import 'alert_cue.dart';

enum AlertNotify { always, background, never }

enum AlertKind {
  levelGranted(AlertCue.levelUp, AlertNotify.always),
  secretMessage(AlertCue.message, AlertNotify.always),
  requestApproved(AlertCue.approved, AlertNotify.background),
  requestRejected(AlertCue.rejected, AlertNotify.background),
  rest(AlertCue.rest, AlertNotify.always),
  newDay(AlertCue.rest, AlertNotify.always, quiet: true),
  shopOpened(AlertCue.shop, AlertNotify.always),
  yourTurn(AlertCue.turn, AlertNotify.background),
  sessionStarted(AlertCue.activation, AlertNotify.always),
  removed(null, AlertNotify.always),
  dmRequest(AlertCue.request, AlertNotify.background);

  const AlertKind(this.cue, this.notify, {this.quiet = false});

  final AlertCue? cue;
  final AlertNotify notify;
  final bool quiet;

  bool get forDm => this == dmRequest;
}
