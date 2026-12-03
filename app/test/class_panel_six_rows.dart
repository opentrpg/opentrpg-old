import 'class_panel_renderer_rows.dart';
import 'class_panel_renderer_slot_rows.dart';

Map<String, Object?> convertEffect(String from, String to, Map<String, int> table) =>
    effectJson('convert', {'from': from, 'to': to, 'table': table});

Map<String, Object?> wizardJson({bool recovery = true}) => panelJson('wizard', 4, [
  actionRowJson(
    'arcane-recovery',
    'Arcane Recovery',
    [recoveryEffect()],
    available: recovery,
    cost: {'resource': 'arcane-recovery', 'amount': 1},
  ),
  rowJson('spellbook', 'list', {
    'feature': 'spellcasting-wizard',
    'icon': 'book',
    'source': 'spellbook',
    'items': [
      {'id': 'magic-missile', 'name': 'Magic Missile', 'detail': '1', 'prepared': true},
      {'id': 'light', 'name': 'Light', 'detail': '0', 'prepared': false},
    ],
  }),
]);

Map<String, Object?> sorcererJson({int used = 1}) => panelJson('sorcerer', 3, [
  rowJson('sorcery-points', 'counter', {
    'feature': 'font-of-magic',
    'icon': 'star',
    'resource': 'sorcery-points',
    'uses': usesJson(3, used),
  }),
  actionRowJson('create-spell-slot', 'Create Spell Slot', [
    convertEffect('sorcery-points', 'slot', {'1': 2, '2': 3}),
  ]),
  actionRowJson('convert-spell-slot', 'Convert Spell Slot', [
    convertEffect('slot', 'sorcery-points', {'1': 1, '2': 2}),
  ]),
  rowJson('metamagic', 'list', {
    'feature': 'metamagic-1',
    'source': 'classFeatures',
    'filter': 'metamagic',
    'items': [
      {
        'id': 'quickened-spell',
        'name': 'Quickened Spell',
        'detail': null,
        'description': ['Cast a spell with a casting time of 1 action as a bonus action.'],
      },
    ],
  }),
  rowJson('wild-tables', 'list', {
    'feature': 'metamagic-1',
    'source': 'rollTables',
    'items': [
      {'id': 'surge-example', 'name': 'Wild surge', 'detail': 'd100'},
    ],
  }),
]);

Map<String, Object?> warlockJson() => panelJson('warlock', 11, [
  rowJson('eldritch-invocations', 'list', {
    'feature': 'eldritch-invocations',
    'icon': 'eye',
    'source': 'classFeatures',
    'filter': 'eldritch-invocations',
    'values': {'known': '4'},
    'valueLabels': {'known': 'Known'},
    'items': [
      {
        'id': 'agonizing-blast',
        'name': 'Agonizing Blast',
        'detail': null,
        'description': ['Add your Charisma modifier to the damage of eldritch blast.'],
      },
    ],
  }),
  rowJson('mystic-arcanum', 'note', {
    'feature': 'mystic-arcanum-6th-level',
    'text': 'Highest spell level of your arcanum spells, each cast once per long rest',
    'values': {'spell-level': '6'},
    'valueLabels': {'spell-level': 'Arcanum level'},
  }),
]);

Map<String, Object?> bardJson({int used = 1}) => panelJson('bard', 9, [
  rowJson('bardic-inspiration', 'die', {
    'feature': 'bardic-inspiration-d6',
    'icon': 'music',
    'resource': 'bardic-inspiration',
    'die': 'd8',
    'uses': usesJson(3, used),
  }),
  rowJson('song-of-rest', 'die', {'feature': 'song-of-rest-d6', 'die': 'd8'}),
  actionRowJson(
    'cutting-words',
    'Cutting Words',
    const [],
    cost: {'resource': 'bardic-inspiration', 'amount': 1},
    costUses: usesJson(3, 1),
  ),
], subclassIndex: 'lore');

Map<String, Object?> rangerJson({bool marking = false}) => panelJson('ranger', 6, [
  rowJson('favored-enemy', 'list', {
    'feature': 'favored-enemy-1-type',
    'source': 'classFeatures',
    'values': {'count': '2'},
    'valueLabels': {'count': 'Count'},
    'items': [
      {'id': 'undead', 'name': 'Undead', 'detail': null},
    ],
  }),
  actionRowJson('hunters-mark', 'Hunter\'s Mark', [
    effectJson('concentrate', {'spell': 'hunters-mark', 'dice': '1d6'}),
  ], active: marking),
  rowJson('extra-attack', 'note', {
    'feature': 'ranger-extra-attack',
    'text': 'Attacks with each Attack action',
    'values': {'attacks': '2'},
    'valueLabels': {'attacks': 'Attacks'},
  }),
]);

Map<String, Object?> rogueJson() => panelJson('rogue', 5, [
  rowJson('sneak-attack', 'die', {
    'feature': 'sneak-attack',
    'icon': 'dice',
    'die': '3d6',
    'crit': true,
  }),
  rowJson('cunning-action', 'note', {
    'feature': 'cunning-action',
    'text': 'Dash, Disengage or Hide',
  }),
]);
