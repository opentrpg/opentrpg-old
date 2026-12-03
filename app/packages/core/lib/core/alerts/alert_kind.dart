enum AlertKind {
  levelGranted,
  rest,
  newDay,
  secretMessage,
  requestResolved,
  shopOpened,
  sessionStarted,
  yourTurn,
  removed,
  dmRequest,
  dmLevelCompleted;

  bool get forDm => this == dmRequest || this == dmLevelCompleted;

  bool get defaultOn => alertDefaults[this] ?? false;
}

const alertDefaults = <AlertKind, bool>{
  AlertKind.levelGranted: true,
  AlertKind.rest: true,
  AlertKind.newDay: false,
  AlertKind.secretMessage: true,
  AlertKind.requestResolved: true,
  AlertKind.shopOpened: true,
  AlertKind.sessionStarted: true,
  AlertKind.yourTurn: true,
  AlertKind.removed: true,
  AlertKind.dmRequest: true,
  AlertKind.dmLevelCompleted: true,
};
