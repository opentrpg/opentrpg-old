import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';
import 'package:opentrpg_dnd5e/items/item_facts.dart';
import 'package:opentrpg_dnd5e/items/item_modes.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_localizations.dart';

import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/item_fakes.dart';

const _modes = [
  {'key': 'filo', 'name': 'Filo'},
  {'key': 'maza', 'name': 'Maza'},
];

Map<String, dynamic> _hammer({String cost = 'BonusAction'}) => {
  'itemId': 'w1',
  'name': 'Martillo doble',
  'attackBonus': 5,
  'damage': '1d8+3',
  'damageType': 'Slashing',
  'properties': <String>[],
  'mode': _modes.first,
  'modes': _modes,
  'switchCost': cost,
};

Map<String, dynamic> _sword() => {
  'itemId': 'w2',
  'name': 'Longsword',
  'attackBonus': 5,
  'damage': '1d8+3',
  'damageType': 'Slashing',
  'properties': <String>[],
  'mode': null,
  'modes': <Object>[],
  'switchCost': null,
};

Map<String, dynamic> _weapon(String dice, String type, {Map<String, int>? requires}) => {
  'damage': {'dice': dice, 'type': type},
  'properties': <String>[],
  'requires': ?requires,
};

Map<String, dynamic> _system({String? active}) => {
  'modes': [
    {'key': 'filo', 'name': 'Filo', 'weapon': _weapon('1d8', 'slashing')},
    {
      'key': 'maza',
      'name': 'Maza',
      'weapon': _weapon('1d12', 'bludgeoning', requires: {'str': 16}),
    },
  ],
  'defaultMode': 'filo',
  'switchCost': 'None',
  'activeMode': ?active,
};

Future<FakeInventoryRepository> _pump(
  WidgetTester tester,
  List<Map<String, dynamic>> attacks,
) async {
  final inventory = FakeInventoryRepository(
    items: {
      'ch1': [makeCharacterItem(id: 'w1', equipped: true), makeCharacterItem(id: 'w2')],
    },
  );
  await pumpCombat(
    tester,
    characters: repoCombat(combat: makeCombatJson(attacks: attacks)),
    inventory: inventory,
  );
  return inventory;
}

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  test('the attack reads its active mode, its modes and the switch cost', () {
    final attack = CombatAttack.fromJson(_hammer());
    expect(attack.mode?.key, 'filo');
    expect(attack.modes.map((m) => m.name), ['Filo', 'Maza']);
    expect(attack.switchCost, SwitchCost.bonusAction);
    expect(attack.hasModes, isTrue);
    final single = CombatAttack.fromJson(_sword());
    expect(
      (single.mode, single.modes.isEmpty, single.switchCost, single.hasModes),
      (null, true, null, false),
    );
  });

  testWidgets('a weapon with several modes shows its active mode and the cost on the row', (
    tester,
  ) async {
    await _pump(tester, [_hammer(), _sword()]);
    final chip = find.byKey(const Key('attack-w1-mode'));
    expect(chip, findsOneWidget);
    expect(find.descendant(of: chip, matching: find.text('Filo · Bonus action')), findsOneWidget);
    expect(find.byKey(const Key('attack-w2-mode')), findsNothing);
  });

  testWidgets('a custom switch cost shows its own text', (tester) async {
    await _pump(tester, [
      {..._hammer(cost: 'Custom'), 'switchText': 'Twist the haft'},
    ]);
    expect(find.text('Filo · Twist the haft'), findsOneWidget);
  });

  testWidgets('choosing another mode patches the entry and reloads the sheet', (tester) async {
    final inventory = await _pump(tester, [_hammer()]);
    await tapCombat(tester, 'attack-w1-mode');
    expect(find.text('Switch mode: Martillo doble'), findsOneWidget);
    expect(find.byKey(const Key('attack-mode-filo')), findsOneWidget);
    await tapCombat(tester, 'attack-mode-maza');
    expect(inventory.patches.single.itemId, 'w1');
    expect(inventory.patches.single.patch.toJson(), {
      'system': {'activeMode': 'maza'},
    });
    expect(find.text('Switched to Maza'), findsOneWidget);
  });

  testWidgets('choosing the active mode sends nothing', (tester) async {
    final inventory = await _pump(tester, [_hammer()]);
    await tapCombat(tester, 'attack-w1-mode');
    await tapCombat(tester, 'attack-mode-filo');
    expect(inventory.patches, isEmpty);
  });

  test('the item facts list each mode with its damage and requirements', () {
    final facts = {for (final f in dnd5eModeFacts(l, _system())) f.label: f.value};
    expect(facts['Mode'], 'Filo');
    expect(facts['Filo'], '1d8 slashing');
    expect(facts['Maza'], '1d12 bludgeoning · Requires Strength 16');
    expect(facts['Mode switch'], 'Free');
    expect(dnd5eModeFacts(l, const {}), isEmpty);
  });

  test('the inventory row shows the active mode of the entry', () {
    const system = Dnd5eUi();
    CharacterItem entry(Map<String, dynamic> state) => CharacterItem(
      id: 'w1',
      effective: EffectiveItem(name: 'Martillo doble', system: _system()),
      system: state,
    );
    expect(system.inventoryItemTags(entry({'activeMode': 'maza'})), ['Mode: Maza']);
    expect(system.inventoryItemTags(entry(const {})), ['Mode: Filo']);
    expect(system.inventoryItemTags(makeCharacterItem()), isEmpty);
  });
}
