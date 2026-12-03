import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';

Map<String, dynamic> enhancementOption(
  String index,
  String name, {
  List<String> appliesTo = const ['weapon'],
  int? minLevel,
  List<String> requires = const [],
  bool available = true,
}) => {
  'index': index,
  'name': name,
  'description': ['Texto de ejemplo.'],
  'minLevel': ?minLevel,
  'requiresOptions': requires,
  'available': available,
  'effects': {
    'appliesTo': appliesTo,
    'attackBonus': 1,
    'damageBonus': 0,
    'armorClassBonus': 0,
    'addProperties': <String>[],
    'damageStep': 0,
  },
};

Map<String, dynamic> enhancementFeature() => {
  'featureIndex': 'forja-ejemplo-mano',
  'featureName': 'Mano experta',
  'classIndex': 'fighter',
  'classLevel': 3,
  'maxPerItem': 1,
  'options': [
    enhancementOption('forja-ejemplo-afilado', 'Afilado'),
    enhancementOption(
      'forja-ejemplo-ardiente',
      'Ardiente',
      minLevel: 5,
      requires: ['forja-ejemplo-afilado'],
      available: false,
    ),
    enhancementOption('forja-ejemplo-reforzado', 'Reforzado', appliesTo: ['armor', 'shield']),
  ],
};

FakeCharactersRepository enhancementRepo({bool feature = true}) =>
    FakeCharactersRepository(characters: [enhancementJson(feature: feature)]);

Map<String, dynamic> enhancementJson({bool feature = true}) => {
  ...makeCharacterJson(status: 'Active'),
  'itemEnhancementFeature': feature ? enhancementFeature() : null,
  'itemEnhancements': [
    {
      'itemId': 'it9',
      'itemName': 'Hacha de ejemplo',
      'options': [
        {'index': 'forja-ejemplo-afilado', 'name': 'Afilado'},
      ],
      'damageDice': '1d10',
      'damageType': 'fire',
      'properties': ['finesse'],
      'breakdowns': {
        'attack': makeBreakdownJson([('item', 'Afilado (Hacha de ejemplo)', 1)]),
      },
    },
  ],
  'grafts': [
    {'itemId': 'g1', 'name': 'Brazo de hierro', 'slot': 'brazos', 'equipped': true},
    {'itemId': 'g2', 'name': 'Brazo de cobre', 'slot': 'brazos', 'equipped': false},
  ],
};

Future<void> openEnhancements(WidgetTester tester, FakeCharactersRepository characters) async {
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
      characters: characters,
      inventory: FakeInventoryRepository(
        items: {
          'ch1': [
            makeCharacterItem(id: 'it1'),
            makeCharacterItem(
              id: 'it2',
              templateId: 't-rope',
              effective: makeEffective(
                name: 'Cuerda',
                category: 'AdventuringGear',
                damageDice: null,
              ),
            ),
          ],
        },
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('tab-detail')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('item-enhancements')));
  await tester.pumpAndSettle();
}

Future<void> tapEnhancement(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
