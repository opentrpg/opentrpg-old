import 'class_panel_row_json.dart';

Map<String, Object?> smiteEffect() => effectJson('spendSlotForDice', {
  'baseDice': '2d8',
  'dicePerLevel': '1d8',
  'cap': 5,
  'bonusVs': '1d8',
});

Map<String, Object?> recoveryEffect({int budget = 2, int maxSlotLevel = 5}) =>
    effectJson('recoverSlots', {'budget': budget, 'maxSlotLevel': maxSlotLevel});

Map<String, Object?> actionRowJson(
  String id,
  String label,
  List<Map<String, Object?>> effects, {
  bool available = true,
  bool active = false,
  Map<String, Object?>? cost,
  Map<String, Object?>? costUses,
}) => rowJson(id, 'action', {
  'feature': id,
  'icon': 'star',
  'label': label,
  'effects': effects,
  'cost': cost,
  'costUses': costUses,
  'available': available,
  'active': active,
});

Map<String, Object?> paladinFullJson({int lohMax = 25, int lohUsed = 5}) =>
    panelJson('paladin', 5, [
      rowJson('divine-sense', 'note', {
        'feature': 'divine-sense',
        'text': 'Uses per long rest',
        'values': {'uses': '4'},
        'valueLabels': {'uses': 'Uses'},
      }),
      rowJson('lay-on-hands', 'pool', {
        'feature': 'lay-on-hands',
        'actionKind': 'action',
        'icon': 'heal',
        'resource': 'lay-on-hands',
        'uses': usesJson(lohMax, lohUsed),
        'spend': 'slider',
        'targets': ['self', 'other'],
      }),
      actionRowJson('divine-smite', 'Divine Smite', [smiteEffect()]),
      rowJson('channel-divinity', 'counter', {
        'feature': 'channel-divinity',
        'icon': 'star',
        'resource': 'channel-divinity',
        'uses': usesJson(1, 0),
      }),
      rowJson('aura-of-protection', 'note', {
        'feature': 'aura-of-protection',
        'text': 'Saving throw bonus for you and friendly creatures within range',
        'values': {'bonus': '3', 'range': '10'},
        'valueLabels': {'bonus': 'Bonus', 'range': 'Range'},
      }),
      actionRowJson(
        'sacred-weapon',
        'Sacred Weapon',
        [
          effectJson('state', {'key': 'sacred-weapon', 'rounds': 10}),
        ],
        cost: {'resource': 'channel-divinity', 'amount': 1},
      ),
    ], subclassIndex: 'devotion');

Map<String, Object?> clericJson() => panelJson('cleric', 10, [
  rowJson('channel-divinity', 'counter', {
    'feature': 'channel-divinity-1-rest',
    'icon': 'star',
    'resource': 'channel-divinity',
    'uses': usesJson(2, 1),
  }),
  actionRowJson(
    'turn-undead',
    'Turn Undead',
    const [],
    cost: {'resource': 'channel-divinity', 'amount': 1},
  ),
  rowJson('destroy-undead', 'note', {
    'feature': 'destroy-undead-cr-1-2-or-below',
    'text': 'Turned undead of this challenge rating or lower are destroyed',
    'values': {'cr': '1'},
    'valueLabels': {'cr': 'Max CR'},
  }),
  actionRowJson('divine-intervention', 'Divine Intervention', [
    effectJson('roll', {
      'expr': '1d100',
      'min': 1,
      'max': 100,
      'label': 'Divine Intervention',
      'compareOp': '<=',
      'compareValue': 10,
    }),
  ]),
  actionRowJson(
    'preserve-life',
    'Preserve Life',
    [
      effectJson('heal', {'expr': '50', 'min': 50, 'max': 50, 'target': 'other'}),
    ],
    cost: {'resource': 'channel-divinity', 'amount': 1},
  ),
], subclassIndex: 'life');

Map<String, Object?> druidJson({bool active = false, bool recovery = true}) =>
    panelJson('druid', 4, [
      actionRowJson(
        'wild-shape',
        'Wild Shape',
        [
          effectJson('state', {'key': 'wild-shape'}),
        ],
        active: active,
        cost: {'resource': 'wild-shape', 'amount': 1},
      ),
      rowJson('wild-shape-forms', 'list', {
        'feature': 'wild-shape-cr-1-4-or-below-no-flying-or-swim-speed',
        'source': 'beasts',
        'values': {'max-cr': '1/2', 'swim': '1', 'fly': '0'},
        'valueLabels': {'max-cr': 'Max. CR', 'swim': 'Swimming forms', 'fly': 'Flying forms'},
        'items': [
          {'id': 'wolf', 'name': 'Wolf', 'detail': '1/4'},
          {'id': 'crocodile', 'name': 'Crocodile', 'detail': '1/2'},
        ],
      }),
      actionRowJson(
        'natural-recovery',
        'Natural Recovery',
        [recoveryEffect()],
        available: recovery,
        cost: {'resource': 'natural-recovery', 'amount': 1},
      ),
    ], subclassIndex: 'land');
