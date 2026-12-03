import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

SpellDetail spellDetailCombat(Map<String, dynamic> json) => SpellDetail.fromJson(json);

final fireBoltCombat = spellDetailCombat({
  'index': 'fire-bolt',
  'name': 'Fire Bolt',
  'level': 0,
  'attackType': 'ranged',
  'damage': {
    'dice': '1d10',
    'type': 'Fire',
    'atCharacterLevel': {'1': '1d10', '5': '2d10', '11': '3d10', '17': '4d10'},
  },
});
final fireballCombat = spellDetailCombat({
  'index': 'fireball',
  'name': 'Fireball',
  'level': 3,
  'dcAbility': 'dex',
  'damage': {
    'dice': '8d6',
    'type': 'Fire',
    'atSlotLevel': {for (var l = 3; l <= 9; l++) '$l': '${l + 5}d6'},
  },
});
final cureWoundsCombat = spellDetailCombat({
  'index': 'cure-wounds',
  'name': 'Cure Wounds',
  'level': 1,
  'healAtSlotLevel': {for (var l = 1; l <= 9; l++) '$l': '${l}d8 + MOD'},
});
final shieldCombat = spellDetailCombat({'index': 'shield', 'name': 'Shield', 'level': 1});
final burningHandsCombat = spellDetailCombat({
  'index': 'burning-hands',
  'name': 'Burning Hands',
  'level': 1,
  'dcAbility': 'dex',
  'damage': {
    'atSlotLevel': {'1': '3d6', '2': '4d6'},
  },
});

FakeCharactersRepository casterCombat({Map<String, dynamic> wizardExtra = const {}}) {
  final json = makeCharacterJson(
    status: 'Active',
    classes: [
      {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
      {'classIndex': 'cleric', 'className': 'Cleric', 'level': 1},
    ],
    spells: [
      {'spellIndex': 'fire-bolt', 'classIndex': 'wizard'},
      {'spellIndex': 'fireball', 'classIndex': 'wizard', 'isPrepared': true},
      {'spellIndex': 'shield', 'classIndex': 'wizard', 'isPrepared': true},
      {'spellIndex': 'burning-hands', 'classIndex': 'wizard'},
      {'spellIndex': 'cure-wounds', 'classIndex': 'cleric', 'alwaysPrepared': true},
    ],
    combat: makeCombatJson(
      spellSlots: [
        {'level': 1, 'max': 4, 'used': 0},
        {'level': 3, 'max': 2, 'used': 0},
        {'level': 4, 'max': 1, 'used': 0},
      ],
    ),
  );
  (json['sheet'] as Map<String, dynamic>)['spellcasting'] = [
    {
      'classIndex': 'wizard',
      'ability': 'int',
      'saveDc': 15,
      'attackBonus': 7,
      'preparedMax': 6,
      ...wizardExtra,
    },
    {'classIndex': 'cleric', 'ability': 'wis', 'saveDc': 11, 'attackBonus': 3, 'preparedMax': 2},
  ];
  return FakeCharactersRepository(characters: [json]);
}

FakeCatalogRepository spellCatalogCombat() => FakeCatalogRepository(
  spellDetails: {
    for (final s in [
      fireBoltCombat,
      fireballCombat,
      cureWoundsCombat,
      shieldCombat,
      burningHandsCombat,
    ])
      s.index: s,
  },
);

final mageArmorCombat = spellDetailCombat({
  'index': 'mage-armor',
  'name': 'Mage Armor',
  'level': 1,
  'castingTime': '1 action',
  'range': 'Touch',
  'duration': '8 hours',
  'description': [
    'You touch a willing creature who is not wearing armor.',
    'The spellDetailCombat ends if the target dons armor.',
  ],
});
final blessCombat = spellDetailCombat({
  'index': 'bless',
  'name': 'Bless',
  'level': 1,
  'castingTime': '1 action',
  'concentration': true,
  'description': ['You blessCombat up to three creatures of your choice within range.'],
});
final trueStrikeCombat = spellDetailCombat({
  'index': 'true-strike',
  'name': 'True Strike',
  'level': 0,
  'castingTime': '1 action',
  'concentration': true,
  'description': ['You point a finger at a target in range.'],
});

FakeCharactersRepository wizardCombat() {
  final json = makeCharacterJson(
    status: 'Active',
    classes: [
      {'classIndex': 'wizard', 'className': 'Wizard', 'level': 5},
    ],
    spells: [
      {'spellIndex': 'fire-bolt', 'classIndex': 'wizard'},
      {'spellIndex': 'true-strike', 'classIndex': 'wizard'},
      {'spellIndex': 'fireball', 'classIndex': 'wizard', 'isPrepared': true},
      {'spellIndex': 'mage-armor', 'classIndex': 'wizard', 'isPrepared': true},
      {'spellIndex': 'bless', 'classIndex': 'wizard', 'isPrepared': true},
    ],
    combat: makeCombatJson(
      spellSlots: [
        {'level': 1, 'max': 4, 'used': 0},
        {'level': 3, 'max': 2, 'used': 0},
      ],
    ),
  );
  (json['sheet'] as Map<String, dynamic>)['spellcasting'] = [
    {'classIndex': 'wizard', 'ability': 'int', 'saveDc': 15, 'attackBonus': 7, 'preparedMax': 6},
  ];
  return FakeCharactersRepository(characters: [json]);
}

FakeCatalogRepository wizardCatalogCombat() => FakeCatalogRepository(
  spellDetails: {
    for (final s in [
      fireBoltCombat,
      fireballCombat,
      mageArmorCombat,
      blessCombat,
      trueStrikeCombat,
    ])
      s.index: s,
  },
);
