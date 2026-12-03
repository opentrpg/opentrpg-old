import 'class_panel_row_json.dart';

export 'class_panel_row_json.dart';

const rageModifiers = [
  {'kind': 'damageBonus', 'value': 3, 'conditionText': 'in melee and using Strength'},
];

Map<String, Object?> barbarianJson({bool active = false, bool available = true}) =>
    panelJson('barbarian', 9, [
      rowJson('rage', 'action', {
        'feature': 'rage',
        'actionKind': 'bonus',
        'icon': 'rage',
        'label': 'Rage',
        'cost': {'resource': 'rage', 'amount': 1},
        'effects': [
          effectJson('state', {'key': 'raging', 'rounds': 10, 'modifiers': rageModifiers}),
        ],
        'costUses': usesJson(4, 1),
        'available': available,
        'active': active,
      }),
      rowJson('rage-damage', 'note', {
        'feature': 'rage',
        'text': 'Rage damage bonus on Strength melee weapon attacks',
        'values': {'bonus': '3'},
        'valueLabels': {'bonus': 'Damage bonus'},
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
        'valueLabels': {'dice': 'Extra dice'},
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
    'valueLabels': {'attacks': 'Attacks'},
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
    'valueLabels': {'dc': 'Save DC'},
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
    'items': [
      {'id': 'surge', 'name': 'Wild surge', 'detail': 'd100'},
    ],
  }),
]);
