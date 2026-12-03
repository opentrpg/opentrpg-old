enum AlertGroup { alerts, game }

enum AlertCue {
  levelUp('level-up', AlertGroup.alerts, 0),
  rest('rest', AlertGroup.alerts, 3),
  message('message', AlertGroup.alerts, 1),
  request('request', AlertGroup.alerts, 5),
  approved('approved', AlertGroup.alerts, 2),
  rejected('rejected', AlertGroup.alerts, 2),
  turn('turn', AlertGroup.alerts, 5),
  shop('shop', AlertGroup.alerts, 4),
  activation('activation', AlertGroup.game, 5),
  dice('dice', AlertGroup.game, 5),
  spend('spend', AlertGroup.game, 5),
  recover('recover', AlertGroup.game, 5),
  damage('damage', AlertGroup.game, 5),
  heal('heal', AlertGroup.game, 5),
  down('down', AlertGroup.game, 5),
  concentration('concentration', AlertGroup.game, 5);

  const AlertCue(this.id, this.group, this.rank);

  final String id;
  final AlertGroup group;
  final int rank;
}
