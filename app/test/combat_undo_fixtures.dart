import 'package:material_ui/material_ui.dart';

import 'helpers/combat_tabs.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show Condition;
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_undo.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

CombatSnapshot snap({
  int hp = 20,
  int temp = 3,
  int successes = 0,
  int failures = 0,
  int exhaustion = 0,
  List<String> conditions = const [],
  String? concentration,
}) => CombatSnapshot(
  hitPoints: hp,
  temporaryHitPoints: temp,
  deathSaveSuccesses: successes,
  deathSaveFailures: failures,
  exhaustionLevel: exhaustion,
  conditions: [for (final c in conditions) CharacterCondition(index: c)],
  concentratingOn: concentration,
);

Future<FakeCharactersRepository> pumpUndo(WidgetTester tester, {Map<String, dynamic>? json}) async {
  final characters = FakeCharactersRepository(
    characters: [json ?? makeCharacterJson(status: 'Active', combat: makeCombatJson())],
  );
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    fakes: AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        conditionList: const [
          Condition(index: 'poisoned', name: 'Poisoned'),
          Condition(index: 'blinded', name: 'Blinded'),
          Condition(index: 'exhaustion', name: 'Exhaustion'),
        ],
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('tab-combat')));
  await tester.pumpAndSettle();
  return characters;
}

String currentHp(WidgetTester tester) => '${serverSheet(tester).hitPointsCurrent}';

Future<void> damageBy(WidgetTester tester, int amount) async {
  await openHpSheet(tester);
  await tester.enterText(find.byKey(const Key('hp-amount')), '$amount');
  await tester.tap(find.byKey(const Key('hp-minus')));
  await tester.pumpAndSettle();
}

Future<void> pressUndo(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('combat-undo')));
  await tester.pumpAndSettle();
}

CharacterDetail serverSheet(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byKey(const Key('combat-view'))))
        .read(characterControllerProvider('ch1'))
        .requireValue;
