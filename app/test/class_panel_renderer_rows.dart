Map<String, Object?> rowJson(String id, String kind, Map<String, Object?> fields) => {
  'id': id,
  'kind': kind,
  'feature': null,
  'actionKind': null,
  'icon': null,
  'label': null,
  'text': null,
  'resource': null,
  'uses': null,
  'spend': null,
  'targets': null,
  'die': null,
  'bonus': null,
  'crit': false,
  'cost': null,
  'effects': null,
  'values': null,
  'source': null,
  'filter': null,
  'items': null,
  'available': true,
  'active': false,
  ...fields,
};

Map<String, Object?> effectJson(String kind, Map<String, Object?> fields) => {
  'kind': kind,
  'resource': null,
  'amount': null,
  'expr': null,
  'min': null,
  'max': null,
  'target': null,
  'from': null,
  'to': null,
  'table': null,
  'budget': null,
  'maxSlotLevel': null,
  'label': null,
  'crit': false,
  'compareOp': null,
  'compareValue': null,
  'key': null,
  'rounds': null,
  'spell': null,
  'baseDice': null,
  'dicePerLevel': null,
  'cap': null,
  'bonusVs': null,
  ...fields,
};

Map<String, Object?> panelJson(
  String classIndex,
  int level,
  List<Map<String, Object?>> rows, {
  String? subclassIndex,
}) => {'classIndex': classIndex, 'subclassIndex': subclassIndex, 'level': level, 'rows': rows};

Map<String, Object?> usesJson(int max, int used) => {'max': max, 'used': used};

Map<String, Object?> barbarianJson({bool active = false, bool available = true}) =>
    panelJson('barbarian', 9, [
      rowJson('rage', 'action', {
        'feature': 'rage',
        'actionKind': 'bonus',
        'icon': 'rage',
        'label': 'Rage',
        'cost': {'resource': 'rage', 'amount': 1},
        'effects': [
          effectJson('state', {'key': 'raging', 'rounds': 10}),
        ],
        'available': available,
        'active': active,
      }),
      rowJson('rage-damage', 'note', {
        'feature': 'rage',
        'text': 'Rage damage bonus on Strength melee weapon attacks',
        'values': {'bonus': '3'},
      }),
      rowJson('reckless-attack', 'action', {
        'feature': 'reckless-attack',
        'icon': 'sword',
        'label': 'Reckless Attack',
        'effects': [
          effectJson('state', {'key': 'reckless', 'rounds': 1}),
        ],
      }),
      rowJson('brutal-critical', 'note', {
        'feature': 'brutal-critical-1-die',
        'text': 'Extra weapon damage dice on a melee critical hit',
        'values': {'dice': '1'},
      }),
    ]);

Map<String, Object?> fighterJson({int used = 0, int level = 5}) => panelJson('fighter', level, [
  rowJson('second-wind', 'action', {
    'feature': 'second-wind',
    'actionKind': 'bonus',
    'icon': 'heal',
    'label': 'Second Wind',
    'cost': {'resource': 'second-wind', 'amount': 1},
    'effects': [
      effectJson('heal', {'expr': '1d10+5', 'min': 6, 'max': 15, 'target': 'self'}),
    ],
    'available': used < 1,
  }),
  rowJson('action-surge', 'counter', {
    'feature': 'action-surge-1-use',
    'icon': 'bolt',
    'resource': 'action-surge',
    'uses': usesJson(1, used),
  }),
  rowJson('extra-attack', 'note', {
    'feature': 'extra-attack-1',
    'text': 'Attacks with each Attack action',
    'values': {'attacks': '2'},
  }),
]);

Map<String, Object?> monkJson({int used = 1}) => panelJson('monk', 5, [
  rowJson('martial-arts', 'die', {
    'feature': 'martial-arts',
    'icon': 'fist',
    'die': 'd6',
    'bonus': '3',
  }),
  rowJson('ki', 'counter', {
    'feature': 'ki',
    'icon': 'star',
    'resource': 'ki',
    'uses': usesJson(5, used),
  }),
  rowJson('ki-save-dc', 'note', {
    'feature': 'ki',
    'text': 'Ki save DC',
    'values': {'dc': '13'},
  }),
  rowJson('flurry-of-blows', 'action', {
    'feature': 'flurry-of-blows',
    'actionKind': 'bonus',
    'icon': 'fist',
    'label': 'Flurry of Blows',
    'cost': {'resource': 'ki', 'amount': 1},
  }),
  rowJson('patient-defense', 'action', {
    'feature': 'patient-defense',
    'actionKind': 'bonus',
    'icon': 'shield',
    'label': 'Patient Defense',
    'cost': {'resource': 'ki', 'amount': 1},
    'effects': [
      effectJson('state', {'key': 'dodging', 'rounds': 1}),
    ],
    'active': true,
  }),
]);

Map<String, Object?> paladinJson() => panelJson('paladin', 5, [
  rowJson('loh', 'pool', {
    'feature': 'lay-on-hands',
    'actionKind': 'action',
    'resource': 'lay-on-hands',
    'uses': usesJson(25, 15),
    'spend': 'slider',
    'targets': ['self', 'other'],
  }),
], subclassIndex: 'devotion');

Map<String, Object?> listsJson() => panelJson('druid', 4, [
  rowJson('forms', 'list', {
    'feature': 'wild-shape',
    'source': 'beasts',
    'items': [
      {'id': 'wolf', 'name': 'Wolf', 'detail': '1/4'},
      {'id': 'bat', 'name': 'Bat', 'detail': '0'},
    ],
  }),
  rowJson('book', 'list', {
    'feature': 'spellbook',
    'source': 'spellbook',
    'items': [
      {'id': 'shield', 'name': 'Shield', 'detail': '1'},
      {'id': 'light', 'name': 'Light', 'detail': '0'},
    ],
  }),
  rowJson('tables', 'list', {
    'feature': 'wild-shape',
    'source': 'rollTables',
    'items': <Object?>[],
  }),
]);
