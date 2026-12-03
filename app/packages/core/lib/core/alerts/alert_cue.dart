enum AlertCue {
  levelUp('level-up'),
  rest('rest'),
  message('message'),
  request('request'),
  approved('approved'),
  rejected('rejected'),
  turn('turn'),
  shop('shop'),
  activation('activation'),
  dice('dice'),
  spend('spend'),
  recover('recover'),
  damage('damage'),
  heal('heal'),
  down('down'),
  concentration('concentration');

  const AlertCue(this.id);

  final String id;
}
