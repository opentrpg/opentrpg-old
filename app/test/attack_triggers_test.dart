import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';

const _saveTrigger = {
  'source': 'Velo de ejemplo (level 1)',
  'whenText': 'the target rolls a natural 1-2 on a saving throw against your spell',
  'naturalMax': 2,
  'roll': 'Save',
  'against': 'Spell',
  'effects': [
    {'kind': 'AutoFail', 'text': 'The roll fails automatically'},
    {'kind': 'RepeatDamageDice', 'text': 'Roll the damage dice again'},
  ],
};

const _weaponTrigger = {
  'source': 'Velo de ejemplo (level 1)',
  'whenText': 'the target rolls a natural 1 on an attack roll against your weapon',
  'naturalMax': 1,
  'roll': 'Attack',
  'against': 'Weapon',
  'effects': [
    {'kind': 'ExtraDamage', 'text': 'Extra damage: 1d6+3', 'dice': '1d6+3'},
    {'kind': 'RepeatDamageDice', 'text': 'Roll the damage dice again'},
  ],
};

Map<String, dynamic> _sheet() => {
  'triggers': [_saveTrigger, _weaponTrigger],
  'senses': {
    'darkvision': {
      'value': 60,
      'breakdown': {'total': 60, 'parts': <Object>[]},
    },
  },
  'attacksPerAction': 2,
  'attacksPerActionSource': 'Velo de ejemplo (level 1)',
  'resistances': [
    {'damageType': 'necrotic', 'source': 'feature', 'label': 'Velo de ejemplo (level 1)'},
  ],
};

void main() {
  test('the sheet reads triggers, senses, attacks per action and sourced resistances', () {
    final sheet = CharacterSheet.fromJson(_sheet());
    expect(sheet.triggers.map((t) => (t.onAttacks, t.onSpellSaves)), [
      (false, true),
      (true, false),
    ]);
    expect(sheet.triggers.first.effects.map((e) => e.kind), [
      TriggerEffectKind.autoFail,
      TriggerEffectKind.repeatDamageDice,
    ]);
    expect(sheet.triggers.last.effects.first.dice, '1d6+3');
    expect(
      (sheet.senses['darkvision']?.value, sheet.senses['darkvision']?.breakdown?.total),
      (60, 60),
    );
    expect(
      (sheet.attacksPerAction, sheet.attacksPerActionSource),
      (2, 'Velo de ejemplo (level 1)'),
    );
    expect(sheet.resistances.single.label, 'Velo de ejemplo (level 1)');
    expect(const CharacterSheet().attacksPerAction, 1);
    expect(damageDiceOnly('2d6+1d4+3'), '2d6+1d4');
    expect(damageDiceOnly('3'), isNull);
  });

  testWidgets('a weapon trigger shows its chip and rolls the extra and the dice again', (
    tester,
  ) async {
    await pumpCombat(
      tester,
      face: 4,
      characters: FakeCharactersRepository(
        characters: [
          makeCharacterJson(status: 'Active', combat: makeCombatJson(), sheetExtra: _sheet()),
        ],
      ),
    );
    expect(find.text(_weaponTrigger['whenText']! as String), findsOneWidget);
    expect(find.text(_saveTrigger['whenText']! as String), findsNothing);
    await tapCombat(tester, 'attack-0-trigger-0-extra');
    expect(find.text('Longsword: extra damage'), findsWidgets);
    expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '7');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tapCombat(tester, 'attack-0-trigger-0-again');
    expect(find.text('Longsword: damage dice again'), findsWidgets);
    expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '4');
  });
}
