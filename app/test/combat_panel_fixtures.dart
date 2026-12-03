Map<String, dynamic> paladinPanelCombat({int loh = 25, int lohUsed = 0}) => {
  'classIndex': 'paladin',
  'level': 5,
  'data': {
    'layOnHands': {'pool': loh, 'used': lohUsed},
    'divineSmite': {
      'slotsByLevel': [
        {'level': 1, 'available': 2, 'extraDice': 2},
        {'level': 2, 'available': 1, 'extraDice': 3},
      ],
    },
    'channelDivinity': {'max': 1, 'used': 0},
    'auraRange': 10,
  },
};

const paladinClassesCombat = [
  {'classIndex': 'paladin', 'className': 'Paladin', 'level': 5},
];
