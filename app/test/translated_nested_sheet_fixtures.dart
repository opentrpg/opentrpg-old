const nidusSheetResourcesJson = [
  {
    'id': '3f77983a-ffcc-41ca-beda-55e5ac2b26b0',
    'key': 'nidus-glow',
    'name': 'Resplandor',
    'max': 1,
    'used': 0,
    'recharge': 'LongRest',
    'isAuto': true,
    'rollOnRest': null,
    'rolls': <Object?>[],
    'rollsPending': false,
    'dice': null,
    'source': 'Inner Heat (raza)',
    'breakdown': {
      'total': 1,
      'parts': [
        {'source': 'feature', 'label': 'Inner Heat (raza)', 'value': 1},
      ],
    },
    'options': <Object?>[],
    'rechargeRoll': null,
    'sourceKind': 'trait',
    'sourceIndex': 'nidus-heat-trait',
    'sourceDescription': 'You run hot.',
    'rechargeText': null,
    'timing': 'Any',
    'allows': <Object?>[],
    'diceBreakdown': null,
    'regain': null,
    'spend': null,
    'playerRestore': false,
    'originalName': 'Glow',
  },
  {
    'id': '76814ea8-5596-4a86-8748-3fc77b2686b7',
    'key': 'nidus-sparks',
    'name': 'Chispas',
    'max': 2,
    'used': 0,
    'recharge': 'Custom',
    'isAuto': true,
    'rollOnRest': null,
    'rolls': <Object?>[],
    'rollsPending': false,
    'dice': null,
    'source': 'Nest Keeper',
    'breakdown': {
      'total': 2,
      'parts': [
        {'source': 'feature', 'label': 'Nest Keeper', 'value': 2},
      ],
    },
    'options': <Object?>[],
    'rechargeRoll': null,
    'sourceKind': null,
    'sourceIndex': null,
    'sourceDescription': null,
    'rechargeText': 'Al alba',
    'timing': 'Any',
    'allows': <Object?>[],
    'diceBreakdown': null,
    'regain': null,
    'spend': null,
    'playerRestore': false,
    'originalName': 'Sparks',
  },
];

const nidusSheetCountersJson = [
  {
    'key': 'nidus-heat',
    'name': 'Calor',
    'value': 0,
    'max': 10,
    'sources': ['DamageTaken'],
    'reset': {'idleRounds': null, 'on': <Object?>[]},
    'thresholds': [
      {'at': 5, 'until': null, 'label': 'Templado', 'active': false},
    ],
    'originalName': 'Heat',
  },
];

const nidusSheetCounterActionsJson = [
  {
    'key': 'nidus-vent',
    'name': 'Desahogo',
    'counter': 'nidus-heat',
    'add': '2',
    'expr': '2',
    'min': 2,
    'max': 2,
    'originalName': 'Vent',
  },
];

const nidusSheetAttacksJson = [
  {
    'itemId': null,
    'name': 'Ataque sin armas',
    'attackBonus': 2,
    'damage': '1',
    'damageType': 'Bludgeoning',
    'versatileDamage': null,
    'range': null,
    'properties': <Object?>[],
    'notes': null,
    'attackBreakdown': {
      'total': 2,
      'parts': [
        {'source': 'ability', 'label': 'Fuerza', 'value': 0},
        {'source': 'proficiency', 'label': 'Competencia', 'value': 2},
      ],
    },
    'damageBreakdown': {
      'total': 0,
      'parts': [
        {'source': 'ability', 'label': 'Fuerza', 'value': 0},
      ],
    },
    'criticalRange': 20,
    'criticalRangeSource': null,
    'warnings': <Object?>[],
    'natural': false,
    'powerAttack': null,
    'mode': null,
    'modes': <Object?>[],
    'switchCost': null,
    'switchText': null,
    'originalName': null,
  },
];

const nidusSheetEntityGrantsJson = [
  {
    'key': 'nidus-shape',
    'kind': 'form',
    'name': 'Forma de polilla',
    'sourceIndex': 'nidus-twin',
    'created': false,
    'originalName': 'Moth Shape',
    'forms': [
      {'index': 'nidus-moth', 'name': 'Nest Moth'},
    ],
  },
];
