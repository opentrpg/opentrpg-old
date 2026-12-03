import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'combat_layout_fixtures.dart';
import 'companion_orders_fixtures.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

final _bolt = SpellDetail.fromJson(const {
  'index': 'fire-bolt',
  'name': 'Fire Bolt',
  'level': 0,
  'range': '120 feet',
});

final _grasp = SpellDetail.fromJson(const {
  'index': 'shocking-grasp',
  'name': 'Shocking Grasp',
  'level': 0,
  'range': 'Touch',
});

FakeCharactersRepository _warlock(Map<String, dynamic> feature, {bool companion = true}) {
  final json = makeCharacterJson(
    status: 'Active',
    spells: const [
      {'spellIndex': 'fire-bolt', 'classIndex': 'warlock', 'isPrepared': true},
      {'spellIndex': 'shocking-grasp', 'classIndex': 'warlock', 'isPrepared': true},
    ],
    combat: makeCombatJson(),
  );
  (json['sheet'] as Map<String, dynamic>)['spellcasting'] = const [
    {'classIndex': 'warlock', 'ability': 'cha', 'saveDc': 13, 'attackBonus': 5, 'preparedMax': 0},
  ];
  final familiar = familiarOrdersCompanionJson();
  return FakeCharactersRepository(
    characters: [
      {
        ...json,
        'companionFeature': feature,
        'companion': companion ? familiar : null,
        'companions': [if (companion) familiar],
      },
    ],
  );
}

Future<void> _pump(WidgetTester tester, FakeCharactersRepository repo) async {
  await layoutPump(
    tester,
    characters: repo,
    catalog: FakeCatalogRepository(spellDetails: {_bolt.index: _bolt, _grasp.index: _grasp}),
  );
  await openCombatSection(tester, 'spells');
}

void main() {
  testWidgets('the owner casts a spell through the familiar, except Touch spells', (tester) async {
    await _pump(tester, _warlock(familiarOrdersFeatureJson()));

    final chip = find.byKey(const Key('spell-channel-fire-bolt-0'));
    expect(find.descendant(of: chip, matching: find.text('Through Brizna')), findsOneWidget);
    expect(find.byKey(const Key('spell-channel-shocking-grasp-0')), findsNothing);
    expect(tester.widget<FilterChip>(chip).selected, isFalse);

    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(chip).selected, isTrue);
  });

  testWidgets('without the channel or a companion the spell rows offer no toggle', (tester) async {
    await _pump(tester, _warlock(familiarOrdersFeatureJson(), companion: false));
    expect(find.byKey(const Key('spell-channel-fire-bolt-0')), findsNothing);

    await _pump(tester, _warlock(thrallOrdersFeatureJson()));
    expect(find.byKey(const Key('spell-channel-fire-bolt-0')), findsNothing);
    expect(find.byKey(const Key('spell-channel-shocking-grasp-0')), findsNothing);
  });
}
